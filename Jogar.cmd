@echo off
cd /d "%~dp0"
if exist "tools\Godot.exe" (
  start "" "tools\Godot.exe" --path "%~dp0." --log-file "%~dp0tools\partida.log"
) else (
  echo Abra project.godot no Godot 4.5 ou posterior e pressione F5.
  pause
)
