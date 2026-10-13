@echo off
setlocal
cd /d "%~dp0"
rem One installed development candidate. Never silently fall back to another EXE.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Verify-InstalledBuild.ps1"
if errorlevel 1 (
  echo HOLD: installed build is missing, changed, or older than the root runtime source.
  echo Export and install the current development candidate before reviewing it.
  pause
  exit /b 1
)
if not exist ".godot" mkdir ".godot"
"%~dp0artifacts\releases\windows\MysteriumShore.exe" --log-file "%~dp0.godot\launch.log" --fullscreen %*
set "LAUNCH_EXIT=%ERRORLEVEL%"
if not "%LAUNCH_EXIT%"=="0" (
  echo Mysterium Shore exited with code %LAUNCH_EXIT%. See .godot\launch.log.
  pause
)
exit /b %LAUNCH_EXIT%
