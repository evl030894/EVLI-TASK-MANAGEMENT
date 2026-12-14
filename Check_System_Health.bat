@echo off
cd /d "%~dp0"
call _loadenv.bat
".venv\Scripts\python.exe" -m scripts.health_check
echo.
echo 0 = healthy, 1 = warnings, 2 = failure.  Exit code: %errorlevel%
pause
