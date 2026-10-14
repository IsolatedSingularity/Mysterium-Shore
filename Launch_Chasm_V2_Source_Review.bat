@echo off
setlocal
cd /d "%~dp0"
echo Chasm V2 SOURCE candidate. Visual review pending. Installed V1 is preserved.
"%~dp0.tools\godot\Godot_v4.7.1-stable_win64.exe" --path "%~dp0." --rendering-method gl_compatibility --fullscreen %*
