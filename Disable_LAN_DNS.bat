@echo off
cd /d "%~dp0"
call _admin.bat "%~f0" || exit /b
echo FIRST remove the server's address from your router's DNS setting, otherwise devices lose internet access.
pause
schtasks /end /tn HotelTask-LanDns >nul 2>&1
schtasks /delete /tn HotelTask-LanDns /f >nul 2>&1
powershell -NoProfile -Command "Get-NetFirewallRule -DisplayName 'HotelTask DNS*' -ErrorAction SilentlyContinue | Remove-NetFirewallRule"
echo DNS helper removed.
pause
