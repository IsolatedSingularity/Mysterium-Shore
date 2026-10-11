@echo off
setlocal

rem Launch the project with the bundled GUI Godot editor/runtime when present.
set "PROJECT_ROOT=%~dp0"
set "PROJECT_ROOT=%PROJECT_ROOT:~0,-1%"
set "BUNDLED_GODOT=%PROJECT_ROOT%\.tools\godot\Godot_v4.7.1-stable_win64.exe"
rem Review worktrees may carry the same verified runtime under its portable name.
if not exist "%BUNDLED_GODOT%" set "BUNDLED_GODOT=%PROJECT_ROOT%\.tools\godot\Godot.exe"
set "LAUNCH_LOG=%PROJECT_ROOT%\.godot\launch.log"

cd /d "%PROJECT_ROOT%"
if not exist "%PROJECT_ROOT%\.godot" mkdir "%PROJECT_ROOT%\.godot"
set "VERSION_LOG=%PROJECT_ROOT%\.godot\runtime-version.txt"

if exist "%BUNDLED_GODOT%" goto launch_bundled

where godot.exe >nul 2>&1
if not errorlevel 1 goto launch_system

echo.
echo Could not find Godot 4.7.1.
echo Expected bundled runtime in "%PROJECT_ROOT%\.tools\godot":
echo   Godot_v4.7.1-stable_win64.exe or Godot.exe
echo Install Godot 4.7.1 or restore the bundled .tools\godot folder, then run this file again.
pause
exit /b 1

:launch_bundled
"%BUNDLED_GODOT%" --version > "%VERSION_LOG%" 2>&1
findstr /b /c:"4.7.1.stable." "%VERSION_LOG%" >nul
if errorlevel 1 goto version_failed
"%BUNDLED_GODOT%" --log-file "%LAUNCH_LOG%" --path "%PROJECT_ROOT%" --fullscreen %*
set "LAUNCH_EXIT=%ERRORLEVEL%"
if not "%LAUNCH_EXIT%"=="0" goto launch_failed
exit /b 0

:launch_system
godot.exe --version > "%VERSION_LOG%" 2>&1
findstr /b /c:"4.7.1.stable." "%VERSION_LOG%" >nul
if errorlevel 1 goto version_failed
godot.exe --log-file "%LAUNCH_LOG%" --path "%PROJECT_ROOT%" --fullscreen %*
set "LAUNCH_EXIT=%ERRORLEVEL%"
if not "%LAUNCH_EXIT%"=="0" goto launch_failed
exit /b 0

:launch_failed
echo.
echo Mysterium Shore exited with code %LAUNCH_EXIT%.
echo Diagnostic log: %LAUNCH_LOG%
pause
exit /b %LAUNCH_EXIT%

:version_failed
echo Mysterium Shore requires Godot 4.7.1 stable.
echo Detected runtime:
type "%VERSION_LOG%"
pause
exit /b 1
