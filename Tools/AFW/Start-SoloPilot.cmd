@echo off
powershell.exe -NoProfile -File "%~dp0scripts\Start-SoloPilot.ps1"
if errorlevel 1 pause
