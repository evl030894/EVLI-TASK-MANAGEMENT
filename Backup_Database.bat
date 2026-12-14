@echo off
setlocal
cd /d "%~dp0"
call _loadenv.bat
".venv\Scripts\python.exe" -m scripts.backup_now --keep 60
set RC=%errorlevel%
rem Optional off-machine copy: set BACKUP_COPY_DIR=\\server\share\hotel-backups in deploy\deploy.env
if defined BACKUP_COPY_DIR robocopy "%~dp0data\backups" "%BACKUP_COPY_DIR%" /E /XO /R:2 /W:5 /NFL /NDL >nul
if not "%RC%"=="0" echo BACKUP FAILED - see message above.
if "%1"=="" pause
exit /b %RC%
