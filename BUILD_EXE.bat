@echo off
setlocal
chcp 65001 >nul
title Weirdwood Survivors - Build EXE

set "GODOT_EXE="
set "PROJECT_DIR=%~dp0"

REM Check common install locations first.
if exist "%ProgramFiles%\Godot\Godot_v4.7.2-stable_win64.exe" set "GODOT_EXE=%ProgramFiles%\Godot\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT_EXE if exist "%LOCALAPPDATA%\Programs\Godot\Godot_v4.7.2-stable_win64.exe" set "GODOT_EXE=%LOCALAPPDATA%\Programs\Godot\Godot_v4.7.2-stable_win64.exe"
if not defined GODOT_EXE if exist "%PROJECT_DIR%Godot_v4.7.2-stable_win64.exe" set "GODOT_EXE=%PROJECT_DIR%Godot_v4.7.2-stable_win64.exe"

REM Fall back to a Godot executable available on PATH.
if not defined GODOT_EXE (
  for %%G in (godot.exe godot4.exe) do (
    for /f "delims=" %%P in ('where %%G 2^>nul') do if not defined GODOT_EXE set "GODOT_EXE=%%P"
  )
)

if not defined GODOT_EXE (
  echo Godot 4.7.2 Standard was not found.
  echo Install it from https://godotengine.org/download/windows/
  echo Or copy Godot_v4.7.2-stable_win64.exe beside this BAT file.
  pause
  exit /b 1
)

if not exist "%PROJECT_DIR%project.godot" (
  echo project.godot was not found in this folder.
  pause
  exit /b 1
)

if not exist "%PROJECT_DIR%build" mkdir "%PROJECT_DIR%build"
echo Using: "%GODOT_EXE%"
echo.
echo Checking project and importing assets...
"%GODOT_EXE%" --headless --editor --path "%PROJECT_DIR%" --quit
if errorlevel 1 (
  echo Project import failed.
  pause
  exit /b 1
)
"%GODOT_EXE%" --headless --path "%PROJECT_DIR%" --check-only --script res://scripts/game.gd
if errorlevel 1 (
  echo GDScript validation failed. Fix the errors above before exporting.
  pause
  exit /b 1
)

echo.
echo Exporting Windows game...
"%GODOT_EXE%" --headless --path "%PROJECT_DIR%" --export-release "Windows Desktop" "%PROJECT_DIR%build\WeirdwoodSurvivors.exe"
if errorlevel 1 (
  echo.
  echo EXPORT FAILED. Install the matching 4.7.2 export templates in Godot.
  pause
  exit /b 1
)

echo.
echo BUILD COMPLETE:
echo %PROJECT_DIR%build\WeirdwoodSurvivors.exe
pause
endlocal
