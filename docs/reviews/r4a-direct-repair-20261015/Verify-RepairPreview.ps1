$ErrorActionPreference = 'Stop'
function Read-Sha256([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $algorithm = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
    finally { $stream.Dispose(); $algorithm.Dispose() }
}
try {
    $receipt = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'preview-receipt.json') -Raw | ConvertFrom-Json
    $exe = Join-Path $PSScriptRoot 'MysteriumShore-R4A-Repair.exe'
    if ((Read-Sha256 $exe) -ne $receipt.exe_sha256) { throw 'Repair EXE identity mismatch.' }
    Write-Output "R4A REPAIR REVIEW / HOLD | source $($receipt.source_commit)"
    Write-Output "SHA256 $($receipt.exe_sha256)"
    exit 0
} catch { Write-Output $_.Exception.Message; exit 1 }
