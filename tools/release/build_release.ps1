param(
    [Parameter(Mandatory = $true)]
    [string]$GodotExecutable
)

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$godotPath = (Resolve-Path $GodotExecutable).Path
$outputDirectory = Join-Path $projectRoot 'artifacts\releases\windows'
New-Item -ItemType Directory -Path $outputDirectory -Force | Out-Null

& $godotPath --headless --log-file (Join-Path $projectRoot '.godot\release_export.log') --path $projectRoot --export-release 'Windows Desktop' (Join-Path $outputDirectory 'MysteriumShore.exe')
if ($LASTEXITCODE -ne 0) {
    throw "Godot export failed with exit code $LASTEXITCODE"
}

$release = Get-Item (Join-Path $outputDirectory 'MysteriumShore.exe')
Write-Output ("RELEASE_BUILD_PASS path={0} size_mb={1:N2}" -f $release.FullName, ($release.Length / 1MB))
