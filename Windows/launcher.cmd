@echo off
setlocal EnableExtensions
title EXEVI_GTA6 - Windows Launcher
cd /d "%~dp0"

set "GAME_EXE=game_scarlett_master.exe"

:MENU
cls
echo ==================================================
echo                  EXEVI_GTA6
echo             WINDOWS GAME LAUNCHER
echo ==================================================
echo.
if exist "%GAME_EXE%" (
  echo [OK] Found %GAME_EXE%
) else (
  echo [!] %GAME_EXE% was not found in:
  echo     %CD%
)
echo.
echo  [1] LAUNCH GAME
echo  [2] LOW SETTINGS - open game settings location
echo  [3] OPEN GAME FOLDER
echo  [4] EXIT
echo.
choice /c 1234 /n /m "Choose an option: "

if errorlevel 4 goto END
if errorlevel 3 goto OPENFOLDER
if errorlevel 2 goto LOWSETTINGS
if errorlevel 1 goto LAUNCH

:LAUNCH
cls
if not exist "%GAME_EXE%" (
  echo ERROR: %GAME_EXE% is missing.
  echo Put EXEVI_GTA6 in the same folder as your game files.
  pause
  goto MENU
)
echo Starting %GAME_EXE%...
echo.
echo NOTE: This launcher starts the executable as Windows provides it.
echo It does not convert Xbox console code or bypass platform checks.
start "" "%CD%\%GAME_EXE%"
if errorlevel 1 (
  echo Windows reported a problem while starting the executable.
  pause
) else (
  echo Start request sent to Windows.
  timeout /t 3 >nul
)
goto MENU

:LOWSETTINGS
cls
echo LOW SETTINGS
echo ==================================================
echo.
echo The exact graphics config format for this build is
echo not known yet. This option opens common game config
echo locations so you can change settings supported by
echo the game without risking random file edits.
echo.
if exist "%LOCALAPPDATA%" start "" "%LOCALAPPDATA%"
if exist "%USERPROFILE%\Documents" start "" "%USERPROFILE%\Documents"
echo.
echo No game files have been modified.
echo.
pause
goto MENU

:OPENFOLDER
start "" "%CD%"
goto MENU

:END
endlocal
exit /b 0
