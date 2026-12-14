@echo off
setlocal enableextensions
rem Restores the program files saved by Deploy_V26.bat (newest data\backups\v25_files_* folder) and restarts.
rem The database is NOT touched: V26 only adds an empty table (task_attachments) that older code ignores.
rem To also undo that, restore a data\backups\hotel_ops_pre_migration_*.db with Restore_Database.bat.
set "PATCH=%~dp0"
pushd "%~dp0.." || exit /b 1
set "PROJ=%CD%"
set "LATEST="
for /f "delims=" %%D in ('dir /b /ad /o-n "%PROJ%\data\backups\v25_files_*" 2^>nul') do if not defined LATEST set "LATEST=%%D"
if not defined LATEST (echo No v25_files_* backup found in data\backups - nothing to roll back. & popd & if /i not "%1"=="quiet" pause & exit /b 1)
set "SRC=%PROJ%\data\backups\%LATEST%"
echo Restoring program files from %SRC% ...
for %%D in (services components modules tests assets database) do (
  if exist "%SRC%\%%D" robocopy "%SRC%\%%D" "%PROJ%\%%D" /MIR /XD __pycache__ /R:1 /W:1 /NFL /NDL /NJH /NJS >nul
)
for %%F in (app.py config.py) do if exist "%SRC%\%%F" copy /Y "%SRC%\%%F" "%PROJ%\%%F" >nul
echo Restarting...
call "%PROJ%\Restart_Hotel_Task_System.bat"
echo Rolled back to the pre-V26 files.
popd
if /i not "%1"=="quiet" pause
exit /b 0
