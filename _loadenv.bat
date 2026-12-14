@echo off
rem Loads deploy\deploy.env into environment variables (internal helper).
cd /d "%~dp0"
if not exist "deploy\deploy.env" copy "deploy\deploy.env.example" "deploy\deploy.env" >nul
for /f "usebackq eol=# tokens=1,* delims==" %%A in ("deploy\deploy.env") do set "%%A=%%B"
if not defined INSTALL_DIR set "INSTALL_DIR=%~dp0"
