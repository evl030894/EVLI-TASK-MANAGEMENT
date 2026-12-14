@echo off
rem Re-launches the calling script as administrator when needed (internal helper).
net session >nul 2>&1
if errorlevel 1 (
  echo Administrator rights are required - requesting them...
  powershell -NoProfile -Command "Start-Process -FilePath '%~1' -Verb RunAs -WorkingDirectory '%~dp0'"
  exit /b 1
)
exit /b 0
