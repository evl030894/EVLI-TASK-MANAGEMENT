@echo off
cd /d "%~dp0"
".venv\Scripts\python.exe" -m scripts.lan_setup watch >> data\logs\lan_watch.log 2>&1
