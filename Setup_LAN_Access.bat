@echo off
rem One-time setup on the SERVER PC (and safe to run again): HTTPS at https://evli-task.management.system
cd /d "%~dp0"
call _admin.bat "%~f0" || exit /b
set "PYX=.venv\Scripts\python.exe"
if not exist "%PYX%" ( echo Run Install_Dependencies.bat first. & pause & exit /b 1 )
if not exist ".env" copy ".env.example" ".env" >nul
echo [1/6] Detecting this server's address...
"%PYX%" -m scripts.lan_setup configure --hostname evli-task.management.system || ( pause & exit /b 1 )
call _loadenv.bat
echo [2/6] Installing and starting the services...
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\Manage_Services.ps1" -Action install -InstallDir "%~dp0." || ( pause & exit /b 1 )
echo [3/6] Waiting for the certificate...
set /a TRIES=0
:WAITCA
if exist "caddy_data\caddy\pki\authorities\local\root.crt" goto HAVECA
set /a TRIES+=1
if %TRIES% GEQ 60 ( echo The HTTPS service did not create a certificate. See services\HotelTask-Caddy.err.log & pause & exit /b 1 )
timeout /t 2 /nobreak >nul
goto WAITCA
:HAVECA
echo [4/6] Setting up the name and certificate on this server...
"%PYX%" -m scripts.lan_setup server || ( pause & exit /b 1 )
echo [5/6] Firewall...
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\Configure_Firewall.ps1" -InstallDir "%~dp0."
echo [6/6] Watching for address changes (every 5 minutes)...
schtasks /create /tn HotelTask-LanWatch /tr "\"%~dp0LAN_Watch.bat\"" /sc minute /mo 5 /ru SYSTEM /rl HIGHEST /f >nul
echo.
echo ============================================================
echo   DONE
echo   On this server and set-up devices:  https://%HOTEL_HOSTNAME%/
echo   New devices type:                   http://%HOTEL_IP%/
echo ============================================================
echo Give the server a DHCP reservation in your router so this address does not change.
pause
