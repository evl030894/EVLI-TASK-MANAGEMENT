@echo off
rem OPTIONAL: lets phones and tablets use the name when the router cannot hold a DNS record.
cd /d "%~dp0"
call _admin.bat "%~f0" || exit /b
call _loadenv.bat
schtasks /create /tn HotelTask-LanDns /tr "\"%~dp0LAN_DNS.bat\"" /sc onstart /ru SYSTEM /rl HIGHEST /f >nul
powershell -NoProfile -Command "$t=Get-ScheduledTask HotelTask-LanDns; $t.Settings.ExecutionTimeLimit='PT0S'; $t.Settings.RestartCount=3; $t.Settings.RestartInterval='PT1M'; $t.Settings.DisallowStartIfOnBatteries=$false; $t.Settings.StopIfGoingOnBatteries=$false; Set-ScheduledTask -InputObject $t" >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "deploy\Configure_Firewall.ps1" -InstallDir "%~dp0."
schtasks /run /tn HotelTask-LanDns >nul
timeout /t 5 /nobreak >nul
nslookup %HOTEL_HOSTNAME% %HOTEL_IP%
echo.
echo If the lookup above shows %HOTEL_IP%, set the DNS server in your router's DHCP settings to %HOTEL_IP%.
echo While that setting is active, devices need this server to be ON to browse the internet.
echo If the lookup failed, see data\logs\lan_dns.log
pause
