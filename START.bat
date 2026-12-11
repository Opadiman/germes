@echo off
cd /d "%~dp0"
echo Starting TTK Hermes website...
echo Keep this window open while you browse the site.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0serve.ps1"
echo.
echo Server stopped.
pause