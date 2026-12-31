@echo off
rem Starts the game on this computer. Pick a class on the menu.
set "GODOT=%~dp0..\Godot-4.8-web-tools\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
	echo I can't find Godot at %GODOT%
	pause
	exit /b 1
)
if not exist "%~dp0.godot\imported" (
	echo Getting ready. This happens once and takes a few minutes.
	"%GODOT%" --headless --path "%~dp0." --import
)
start "" "%GODOT%" --path "%~dp0."
