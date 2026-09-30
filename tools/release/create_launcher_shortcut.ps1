$ErrorActionPreference = 'Stop'
$shoreRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$shoreShell = New-Object -ComObject WScript.Shell
$shoreLink = $shoreShell.CreateShortcut((Join-Path $shoreRoot 'Mysterium Shore.lnk'))
$shoreLink.TargetPath = Join-Path $shoreRoot 'Launch_Mysterium_Shore.bat'
$shoreLink.WorkingDirectory = $shoreRoot
$shoreLink.IconLocation = (Join-Path $shoreRoot 'assets/icons/lighthouse.ico') + ',0'
$shoreLink.Description = 'Mysterium Shore'
$shoreLink.Save()
Write-Output "Created launcher shortcut in $shoreRoot"
