@echo off
setlocal
cd /d "%~dp0"
rem Latest connected switchbacks / stronger fog / enlarged buoy REVIEW, R5 incomplete. Exact EXE and source are checked below.
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\Verify-InstalledBuild.ps1"
if errorlevel 1 (
  echo HOLD: installed preview, nomination, or nominated source failed verification.
  echo Re-export and nominate the intended preview. No older fallback will launch.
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
