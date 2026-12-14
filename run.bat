@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"
rem When the Windows services are installed, use them instead of starting a second server.
sc query HotelTask-App >nul 2>&1
if not errorlevel 1 ( call Start_Hotel_Task_System.bat & exit /b )
title Hotel Operations ^& Maintenance Management System
chcp 65001 >nul
set PYTHONUTF8=1
if not exist logs mkdir logs
set "LOG=logs\startup.log"
echo ==== %date% %time% start ==== >> "%LOG%"

rem ---- 1. Python 3.12+ (python.exe or the py launcher) -------------------------------------------------
set "PY="
where python >nul 2>nul && python -c "import sys; sys.exit(0 if sys.version_info >= (3,12) else 1)" 2>nul && set "PY=python"
if not defined PY (
  where py >nul 2>nul && py -3.12 -c "import sys" 2>nul && set "PY=py -3.12"
)
if not defined PY (
  echo Python 3.12 or newer was not found.
  echo Install it from https://www.python.org/downloads/ and tick "Add python.exe to PATH", then run this file again.
  pause & exit /b 1
)

rem ---- 2. Virtual environment ---------------------------------------------------------------------------
if not exist ".venv\Scripts\python.exe" (
  echo Creating virtual environment...
  %PY% -m venv .venv >> "%LOG%" 2>&1 || (echo Failed to create the virtual environment. See %LOG% & pause & exit /b 1)
)
call ".venv\Scripts\activate.bat"

rem ---- 3. Dependencies: install when never installed, when requirements.txt changed, or when imports fail -------
set "NEED_DEPS=0"
set "REQHASH="
for /f "delims=" %%H in ('python -c "import hashlib;print(hashlib.sha256(open('requirements.txt','rb').read()).hexdigest())"') do set "REQHASH=%%H"
set "OLDHASH="
if exist ".venv\.deps_hash" set /p OLDHASH=<".venv\.deps_hash"
if "!REQHASH!"=="" set "NEED_DEPS=1"
if not "!REQHASH!"=="!OLDHASH!" set "NEED_DEPS=1"
python -c "import streamlit, sqlalchemy, plotly, pandas, numpy, openpyxl, reportlab" >nul 2>nul
if errorlevel 1 set "NEED_DEPS=1"
if "!NEED_DEPS!"=="1" (
  echo Installing / updating dependencies - this needs internet and can take a few minutes...
  python -m pip install --upgrade pip >> "%LOG%" 2>&1
  python -m pip install -r requirements.txt >> "%LOG%" 2>&1
  if errorlevel 1 (
    echo.
    echo Dependency installation FAILED. Check the internet connection, then run this file again.
    echo Last lines of %LOG%:
    powershell -NoProfile -Command "Get-Content '%LOG%' -Tail 15"
    pause & exit /b 1
  )
  python -c "import streamlit, sqlalchemy, plotly, pandas, numpy, openpyxl, reportlab" >> "%LOG%" 2>&1
  if errorlevel 1 (
    echo Packages were installed but could not be imported. Last lines of %LOG%:
    powershell -NoProfile -Command "Get-Content '%LOG%' -Tail 15"
    pause & exit /b 1
  )
  echo !REQHASH!> ".venv\.deps_hash"
)

if not exist ".env" copy ".env.example" ".env" >nul

rem ---- 4. Database: backup, migrate, seed (existing data is never reset) -------------------------------
echo Checking database (an automatic backup is taken before any upgrade)...
python -m database.init_db --create-admin 2>> "%LOG%"
if errorlevel 1 (
  echo.
  echo The database could not be initialised or upgraded. Nothing was started.
  echo Last lines of %LOG%:
  powershell -NoProfile -Command "Get-Content '%LOG%' -Tail 15"
  echo.
  echo If a pre-upgrade backup exists in data\backups ^(hotel_ops_pre_migration_*.db^) and the error mentions a migration,
  echo close this window, copy that file over data\maintenance.db and send the lines above to support.
  pause & exit /b 1
)

rem ---- 5. Host / port, and detect an already-running server ---------------------------------------------
for /f "delims=" %%H in ('python -c "import config;print(config.HOST)"') do set APP_HOST=%%H
for /f "delims=" %%P in ('python -c "import config;print(config.PORT)"') do set APP_PORT=%%P
netstat -ano | findstr /R /C:":%APP_PORT% .*LISTENING" >nul
if not errorlevel 1 (
  echo The application already appears to be running on port %APP_PORT%. Opening it in your browser.
  start "" "http://localhost:%APP_PORT%"
  timeout /t 3 >nul & exit /b 0
)

rem ---- 6. Run, restarting automatically (max 5 times) if the server crashes -----------------------------
set TRIES=0
start "" "http://localhost:%APP_PORT%"
:run
echo Starting on http://%APP_HOST%:%APP_PORT%  (close this window to stop the server)
echo ---- %date% %time% server start >> "%LOG%"
streamlit run app.py --server.address %APP_HOST% --server.port %APP_PORT% --browser.gatherUsageStats false --server.headless true 2>> "%LOG%"
set CODE=%errorlevel%
echo ---- %date% %time% server stopped ^(exit %CODE%^) >> "%LOG%"
if %CODE%==0 goto :end
set /a TRIES+=1
if %TRIES% GEQ 5 (echo The server stopped unexpectedly 5 times. See %LOG% & goto :end)
echo The server stopped unexpectedly ^(exit %CODE%^). Restarting in 5 seconds... & timeout /t 5 >nul
goto :run
:end
pause
