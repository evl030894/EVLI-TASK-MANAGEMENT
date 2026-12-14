@echo off
cd /d "%~dp0"
".venv\Scripts\python.exe" -u -m scripts.lan_dns >> data\logs\lan_dns.log 2>&1
