@echo off
setlocal
cd /d "%~dp0"
call _admin.bat "%~f0" || exit /b
call _loadenv.bat
echo === RESTORE DATABASE ===  ^(a safety copy of the current database is made first^)
".venv\Scripts\python.exe" -m scripts.restore_backup
echo.
set /p FILE=Type the backup file name to restore ^(or press Enter to cancel^): 
if "%FILE%"=="" exit /b 0
set /p SURE=This replaces ALL current data with that backup. Type RESTORE to continue: 
if /i not "%SURE%"=="RESTORE" ( echo Cancelled. & pause & exit /b 0 )
net stop HotelTask-Caddy >nul 2>&1
net stop HotelTask-App >nul 2>&1
".venv\Scripts\python.exe" -m scripts.restore_backup "%FILE%"
net start HotelTask-App >nul 2>&1
net start HotelTask-Caddy >nul 2>&1
pause
