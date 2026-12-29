$ErrorActionPreference = 'Stop'
function Read-Sha256([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $algorithm = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
    finally { $stream.Dispose(); $algorithm.Dispose() }
}
try {
    $projectRoot = Split-Path $PSScriptRoot
    $release = Join-Path $projectRoot 'artifacts\releases\windows'
    $exePath = Join-Path $release 'MysteriumShore.exe'
    $receiptPath = Join-Path $release 'build-manifest.json'
    if (-not (Test-Path -LiteralPath $exePath -PathType Leaf)) {
        throw 'Installed executable missing: artifacts\releases\windows\MysteriumShore.exe'
    }
    if (-not (Test-Path -LiteralPath $receiptPath -PathType Leaf)) {
        throw 'Build receipt missing: artifacts\releases\windows\build-manifest.json'
    }
    $manifest = Get-Content -LiteralPath $receiptPath -Raw | ConvertFrom-Json
    $actualSha = Read-Sha256 $exePath
    if ($actualSha -ne $manifest.sha256) {
        throw "Installed EXE SHA256 mismatch. Expected $($manifest.sha256), got $actualSha."
    }
    Write-Output "Verified MysteriumShore.exe ($($manifest.source_commit)) SHA256=$actualSha"
    exit 0
} catch {
    Write-Output $_.Exception.Message
    exit 1
}
