@echo off
setlocal EnableExtensions
title EXEVI_GTA6 - Windows Launcher
cd /d "%~dp0"

rem OpenScarlett can be placed in a folder named OpenScarlett beside this launcher,
rem or configured through the OPENSCARLETT_DIR environment variable.
set "XSL_DIR=%~dp0OpenScarlett"
if defined OPENSCARLETT_DIR set "XSL_DIR=%OPENSCARLETT_DIR%"

:MENU
cls
echo ==================================================
echo                  EXEVI_GTA6
echo        XBOX SCARLETT COMPATIBILITY LAUNCHER
echo ==================================================
echo.
if exist "%CD%\MicrosoftGame.config" (
  echo [OK] MicrosoftGame.config found
) else (
  echo [!] MicrosoftGame.config not found in this folder
)
if exist "%XSL_DIR%\tools\xsl-run" (
  echo [OK] OpenScarlett launcher found
) else (
  echo [!] OpenScarlett not found
)
echo.
echo  [1] LAUNCH THROUGH OPENSCARLETT
echo  [2] LOW SETTINGS - open config locations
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
echo EXEVI_GTA6 - OpenScarlett
echo ==================================================
echo.
if not exist "%XSL_DIR%\tools\xsl-run" (
  echo ERROR: OpenScarlett was not found.
  echo.
  echo Place a built OpenScarlett folder named "OpenScarlett"
  echo next to launcher.cmd, or set OPENSCARLETT_DIR to its path.
  echo The folder must contain tools\xsl-run and the built layer files.
  echo See README.txt for the project link and setup notes.
  echo.
  pause
  goto MENU
)
if not exist "%CD%\MicrosoftGame.config" (
  echo ERROR: MicrosoftGame.config is missing from this game folder.
  echo OpenScarlett expects an unpacked game folder containing
  echo MicrosoftGame.config and the game's executable.
  echo This launcher will not guess the game's startup configuration.
  echo.
  pause
  goto MENU
)
where py >nul 2>nul
if errorlevel 1 (
  where python >nul 2>nul
  if errorlevel 1 (
    echo ERROR: Python 3 was not found.
    echo Install Python 3, then try again.
    echo.
    pause
    goto MENU
  )
  set "PYTHON_CMD=python"
) else (
  set "PYTHON_CMD=py -3"
)
echo Starting the game folder through OpenScarlett...
echo Game folder: %CD%
echo Compatibility is not guaranteed. GTA VI has not been verified
echo with OpenScarlett, and this PC's GTX 960 may be unsupported.
echo.
%PYTHON_CMD% "%XSL_DIR%\tools\xsl-run" "%CD%"
if errorlevel 1 (
  echo.
  echo OpenScarlett returned an error. Read the messages above.
  pause
)
goto MENU

:LOWSETTINGS
cls
echo LOW SETTINGS
echo ==================================================
echo.
echo The graphics configuration format for this game build
echo has not been verified. This option only opens common
echo user configuration locations and does not edit files.
echo.
if exist "%LOCALAPPDATA%" start "" "%LOCALAPPDATA%"
if exist "%USERPROFILE%\Documents" start "" "%USERPROFILE%\Documents"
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
