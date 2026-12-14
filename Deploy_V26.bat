@echo off
setlocal enableextensions
rem ============================================================================================
rem  Hotel Operations System V26 - one-click deploy.
rem  Put this folder (v26_patch13) INSIDE your project folder (next to app.py), then double-click.
rem  It: checks the project -> backs up the database -> backs up the current code -> copies V26 in
rem      -> runs the V26 self-tests (on temporary databases only; your live data is not read) -> restarts the system.  If anything fails it stops or rolls back.
rem ============================================================================================
set "PATCH=%~dp0"
set "PROJ=%~dp0.."
pushd "%PROJ%" || (echo Cannot open the project folder. & pause & exit /b 1)
set "PROJ=%CD%"
if not exist "%PROJ%\app.py" (echo ERROR: app.py not found in "%PROJ%". Put the v26_patch13 folder inside the project folder. & goto :fail)
if not exist "%PROJ%\.venv\Scripts\python.exe" (echo ERROR: .venv not found. Run Install_Dependencies.bat first. & goto :fail)
if not exist "%PATCH%services\task_insights.py" (echo ERROR: this does not look like the V26 patch folder. & goto :fail)

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd_HHmmss"') do set "STAMP=%%i"
set "CODEBK=%PROJ%\data\backups\v25_files_%STAMP%"

echo.
echo [1/5] Backing up the database...
call "%PROJ%\Backup_Database.bat" nopause
if errorlevel 1 (echo ERROR: database backup failed - nothing was changed. & goto :fail)

echo.
echo [2/5] Backing up the current program files to "%CODEBK%" ...
mkdir "%CODEBK%" || goto :fail
for %%D in (services components modules tests assets database) do (
  if exist "%PROJ%\%%D" robocopy "%PROJ%\%%D" "%CODEBK%\%%D" /E /XD __pycache__ /R:1 /W:1 /NFL /NDL /NJH /NJS >nul
  if errorlevel 8 (echo ERROR: could not back up %%D - nothing was changed. & goto :fail)
)
for %%F in (app.py config.py) do copy /Y "%PROJ%\%%F" "%CODEBK%\%%F" >nul

echo.
echo [3/5] Installing V26 files...
robocopy "%PATCH%." "%PROJ%" /E /XF Deploy_V26.bat Rollback_V26.bat /XD __pycache__ /R:1 /W:1 /NFL /NDL /NJH /NJS >nul
if errorlevel 8 (echo ERROR: copy failed - rolling back. & goto :rollback)

echo.
echo [4/5] Running the V26 self-tests (about 20 seconds)...
"%PROJ%\.venv\Scripts\python.exe" -m unittest tests.test_v26_insights tests.test_v26_attachments.TestAttachments tests.test_dashboard_kpis
if errorlevel 1 (echo ERROR: self-tests failed - rolling back. & goto :rollback)

echo.
echo [5/5] Restarting the system (the database is upgraded automatically at start-up; a backup is made first)...
call "%PROJ%\Restart_Hotel_Task_System.bat"
echo.
echo DONE. Open the system, sign in and check: Task Dashboard, Calendar View, Live Monitoring, Department Dashboard, Task Reports.
echo Roll back at any time with Rollback_V26.bat (this folder). Backups are in data\backups.
popd
pause
exit /b 0

:rollback
call "%PATCH%Rollback_V26.bat" quiet
:fail
echo.
echo Deployment did NOT complete. Your database backup (if step 1 ran) is in data\backups.
popd
pause
exit /b 1
