@echo off
set "GODOT_EXE=C:\Users\josapton\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"

if exist "%GODOT_EXE%" (
    start "" "%GODOT_EXE%" --path "%~dp0."
) else (
    echo Godot executable not found at %GODOT_EXE%
    echo Opening with default system Godot...
    godot --path "%~dp0."
)
