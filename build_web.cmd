@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\web\build_web.ps1"
pause
