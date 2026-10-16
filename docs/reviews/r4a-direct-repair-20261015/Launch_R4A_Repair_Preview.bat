@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Verify-RepairPreview.ps1"
if errorlevel 1 (pause & exit /b 1)
echo REJECTED OPTICAL CANDIDATE: crossing band remains. Diagnostic review only.
echo The normal installed game has not been replaced.
"%~dp0MysteriumShore-R4A-Repair.exe" --windowed --log-file "%~dp0preview-launch.log" %*
exit /b %ERRORLEVEL%
