@echo off
setlocal
cd /d "%~dp0"
call _loadenv.bat
set "PYX=.venv\Scripts\python.exe"
echo ============================================================
echo   HOTEL TASK SYSTEM - START
echo ============================================================
echo [1/6] Checking dependencies...
if not exist "%PYX%" ( echo   Missing virtual environment - run Install_Dependencies.bat first. & pause & exit /b 1 )
if not exist ".env" ( copy ".env.example" ".env" >nul & echo   Created .env from .env.example )
echo [2/6] Checking configuration...
"%PYX%" -c "import config" || ( echo   Configuration error - see message above. & pause & exit /b 1 )
echo [3/6] Checking the database...
if defined PG_SERVICE ( sc query "%PG_SERVICE%" 2>nul | find "RUNNING" >nul || ( sc query "%PG_SERVICE%" >nul 2>&1 && net start "%PG_SERVICE%" ) )
"%PYX%" -m database.init_db || ( echo   Database check failed - nothing was started. See data\logs. & pause & exit /b 1 )
"%PYX%" -c "import config; from database.db import Database; import sys; sys.exit(0 if Database(config.DATABASE_URL).scalar('SELECT COUNT(*) FROM users') else 3)"
if errorlevel 3 (
  echo.
  echo   This database has no users. Creating the default administrator...
  "%PYX%" -m database.init_db --default-admin
)

rem ---- which mode?  Services installed = LAN / HTTPS mode.  Otherwise = local mode on this PC.
sc query HotelTask-App >nul 2>&1
if %errorlevel%==0 goto SERVICE_MODE

:LOCAL_MODE
echo [4/6] Windows services are not installed - starting in LOCAL mode ^(this PC only^).
echo       For LAN + HTTPS access run Setup_LAN_Access.bat once.
netstat -ano | findstr /R /C:":%APP_PORT% .*LISTENING" >nul && ( echo   Application is already running on port %APP_PORT%. & goto LOCAL_WAIT )
if not exist "data\logs" mkdir "data\logs"
start "Hotel Task System (do not close)" /min cmd /c ""%PYX%" -m streamlit run app.py --server.address 127.0.0.1 --server.port %APP_PORT% --server.headless true --browser.gatherUsageStats false >> data\logs\streamlit_console.log 2>&1"
echo [5/6] HTTPS is not used in local mode.
:LOCAL_WAIT
echo [6/6] Waiting until the application is ready ^(up to 90 s^)...
"%PYX%" -m scripts.health_check --wait 90 --local
if errorlevel 2 ( echo. & echo   The application did not become healthy. See data\logs\streamlit_console.log & pause & exit /b 2 )
echo Opening http://127.0.0.1:%APP_PORT%/
start "" "http://127.0.0.1:%APP_PORT%/"
exit /b 0

:SERVICE_MODE
net session >nul 2>&1
if errorlevel 1 ( echo   Administrator rights are needed to start services - requesting them... & powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs -WorkingDirectory '%~dp0'" & exit /b )
"%PYX%" -m scripts.lan_setup watch
call _loadenv.bat
echo [4/6] Starting the application service...
rem A copy started by run.bat keeps the port busy, so the service exits. Stop that copy first.
sc query HotelTask-App | find "RUNNING" >nul && goto PORT_OK
for /f "tokens=5" %%P in ('netstat -ano ^| findstr /R /C:":%APP_PORT% .*LISTENING"') do (
  tasklist /FI "PID eq %%P" | find /I "python" >nul && ( echo   Stopping another copy of the app on port %APP_PORT% ^(PID %%P^)... & taskkill /PID %%P /F >nul )
)
:PORT_OK
sc query HotelTask-App | find "RUNNING" >nul || net start HotelTask-App
echo [5/6] Starting HTTPS ^(Caddy^)...
sc query HotelTask-Caddy | find "RUNNING" >nul || net start HotelTask-Caddy
"%PYX%" -m scripts.lan_setup server
echo [6/6] Waiting until the system is ready and the HTTPS endpoint answers ^(up to 90 s^)...
"%PYX%" -m scripts.health_check --wait 90
if errorlevel 2 ( echo. & echo   The system did not become healthy. See the lines above and data\logs. & pause & exit /b 2 )
echo Opening https://%HOTEL_HOSTNAME%/
start "" "https://%HOTEL_HOSTNAME%/"
exit /b 0
