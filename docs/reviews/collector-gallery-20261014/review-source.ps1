$ErrorActionPreference = 'Stop'
$galleryRoot = (Resolve-Path (Join-Path $PSScriptRoot '../../..')).Path
$godotExecutable = 'C:\Users\hunkb\OneDrive\Documents\Embryo\Shore\.tools\godot\Godot_v4.7.1-stable_win64_console.exe'
& $godotExecutable --path $galleryRoot --resolution 960x540
