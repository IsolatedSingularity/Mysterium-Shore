$ErrorActionPreference = 'Stop'
function Read-Sha256([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $algorithm = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','') }
    finally { $stream.Dispose(); $algorithm.Dispose() }
}
try {
    $projectRoot = Split-Path $PSScriptRoot
    $release = Join-Path $projectRoot 'artifacts/releases/windows'
    $manifest = Get-Content -LiteralPath (Join-Path $release 'build-manifest.json') -Raw | ConvertFrom-Json
    $exe = Join-Path $release 'MysteriumShore.exe'
    if ((Read-Sha256 $exe) -ne $manifest.sha256) {
        throw 'Installed EXE SHA256 does not match its build receipt.'
    }
    if (-not $manifest.runtime_files) { throw 'Build receipt predates root runtime verification.' }
    foreach ($entry in $manifest.runtime_files.PSObject.Properties) {
        $path = Join-Path $projectRoot $entry.Name
        if (-not (Test-Path -LiteralPath $path) -or (Read-Sha256 $path) -ne $entry.Value) {
            throw "Runtime source differs from installed candidate: $($entry.Name)"
        }
    }
    $roots = @('src','shaders','assets','scenes') | ForEach-Object { Join-Path $projectRoot $_ }
    $runtime = @(Get-ChildItem -LiteralPath $roots -File -Recurse | Where-Object { $_.Extension -notin '.uid','.import' })
    if ($runtime.Count -ne $manifest.runtime_file_count) { throw 'Runtime resource inventory changed.' }
    Write-Output "Installed candidate: $($manifest.source_commit) SHA256=$($manifest.sha256)"
    exit 0
} catch {
    Write-Output $_.Exception.Message
    exit 1
}
