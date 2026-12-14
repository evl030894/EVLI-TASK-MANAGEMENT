@echo off
cd /d "%~dp0"
call _admin.bat "%~f0" || exit /b
call _loadenv.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\Manage_Services.ps1" -Action uninstall -InstallDir "%~dp0."
pause
