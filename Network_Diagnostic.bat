@echo off
cd /d "%~dp0"
call _loadenv.bat
if exist ".venv\Scripts\python.exe" ( ".venv\Scripts\python.exe" -m scripts.network_diagnostic %HOTEL_HOSTNAME% %HOTEL_IP% %* ) else ( python -m scripts.network_diagnostic %HOTEL_HOSTNAME% %HOTEL_IP% %* )
pause
