@echo off
setlocal
chcp 65001 >nul
title Weirdwood Survivors - Build EXE

REM Find the Godot executable next to this BAT file.
set "GODOT_EXE=%~dp0Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT_EXE%" (
  echo Godot executable was not found beside this BAT file.
  echo Expected file:
  echo %GODOT_EXE%
  echo.
  echo Copy Godot_v4.7.2-stable_win64.exe into this project folder,
  echo next to project.godot and BUILD_EXE.bat.
  pause
  exit /b 1
)

if not exist "%~dp0project.godot" (
  echo project.godot was not found. Run this BAT from the extracted project folder.
  pause
  exit /b 1
)

if not exist "%~dp0build" mkdir "%~dp0build"
echo Using Godot 4.7.2:
echo "%GODOT_EXE%"
echo.
echo Exporting Windows build...
"%GODOT_EXE%" --headless --path "%~dp0" --export-release "Windows Desktop" "%~dp0build\WeirdwoodSurvivors.exe"
if errorlevel 1 (
  echo.
  echo EXPORT FAILED. Check the Godot error messages above.
  pause
  exit /b 1
)
echo.
echo BUILD COMPLETE:
echo %~dp0build\WeirdwoodSurvivors.exe
pause
endlocal
