@echo off
cd /d "%~dp0"
call _admin.bat "%~f0" || exit /b
call _loadenv.bat
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\Configure_Firewall.ps1" -InstallDir "%~dp0."
pause
