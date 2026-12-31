@echo off
rem Opens the project in the standard Godot, which can export it to the web. The C# edition can only export it for Windows.
set "GODOT=%~dp0..\Godot-4.8-web-tools\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
  echo Godot is not at "%GODOT%".
  pause
  exit /b 1
)
start "" "%GODOT%" --editor --path "%~dp0."
