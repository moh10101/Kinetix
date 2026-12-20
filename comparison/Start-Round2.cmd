@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -File ".\Round2.ps1"
echo.
pause
