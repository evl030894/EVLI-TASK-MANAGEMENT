@echo off
setlocal
cd /d "%~dp0"
call _loadenv.bat
echo === Hotel Task System: install dependencies ===
set "PY="
where python >nul 2>nul && python -c "import sys; sys.exit(0 if sys.version_info >= (3,12) else 1)" 2>nul && set "PY=python"
if not defined PY ( where py >nul 2>nul && py -3 -c "import sys; sys.exit(0 if sys.version_info >= (3,12) else 1)" 2>nul && set "PY=py -3" )
if not defined PY ( echo Python 3.12+ was not found on this host PC. Install it from python.org ^(tick "Add python.exe to PATH"^) and run this again. & pause & exit /b 1 )
if not exist ".venv\Scripts\python.exe" ( %PY% -m venv .venv || ( echo Could not create the virtual environment. & pause & exit /b 1 ) )
".venv\Scripts\python.exe" -m pip install --upgrade pip
".venv\Scripts\python.exe" -m pip install -r requirements.txt || ( echo Package installation failed - check the internet connection. & pause & exit /b 1 )
if not exist ".env" copy ".env.example" ".env" >nul
echo Downloading Caddy and WinSW ^(official sources^)...
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\Download_Tools.ps1" -InstallDir "%~dp0."
echo.
echo Done. Edit deploy\deploy.env ^(hostname, IP, LAN range^) and .env ^(database^), then run Install_Windows_Services.bat.
pause
