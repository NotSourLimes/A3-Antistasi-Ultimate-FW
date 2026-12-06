@echo off
powershell.exe -NoProfile -File "%~dp0scripts\Start-SoloPilot.ps1" -FittingRoom
if errorlevel 1 pause
