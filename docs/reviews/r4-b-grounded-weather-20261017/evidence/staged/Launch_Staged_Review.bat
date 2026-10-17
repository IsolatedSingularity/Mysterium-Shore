@echo off
setlocal
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Verify-Staged.ps1"
if errorlevel 1 exit /b 1
"%~dp0MysteriumShore.exe" --log-file "%~dp0review-launch.log" --fullscreen %*
exit /b %ERRORLEVEL%
