@echo off
setlocal
cd /d "%~dp0"
rem Explicit historical review. Verify the immutable receipt, not current source.
powershell.exe -NoProfile -Command "$p='artifacts/releases/windows/'; $m=Get-Content ($p+'build-manifest.json') -Raw | ConvertFrom-Json; if ((Get-FileHash ($p+'MysteriumShore.exe') -Algorithm SHA256).Hash -ne $m.sha256) { exit 1 }; Write-Output ('Preserved V1 source: '+$m.source_commit)"
if errorlevel 1 exit /b 1
"%~dp0artifacts\releases\windows\MysteriumShore.exe" --fullscreen %*
