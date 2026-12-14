@echo off
cd /d "%~dp0"
call _loadenv.bat
sc query HotelTask-App >nul 2>&1
if %errorlevel%==0 (
  call _admin.bat "%~f0" || exit /b
  echo Stopping HTTPS then the application ^(database data is safe^).
  net stop HotelTask-Caddy
  net stop HotelTask-App
) else (
  echo Stopping the local application on port %APP_PORT%...
  for /f "tokens=5" %%P in ('netstat -ano ^| findstr /R /C:":%APP_PORT% .*LISTENING"') do taskkill /PID %%P /F >nul 2>&1
)
echo Stopped.
pause
