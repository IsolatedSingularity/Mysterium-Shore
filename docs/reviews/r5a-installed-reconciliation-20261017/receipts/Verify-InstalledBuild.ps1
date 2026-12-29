$ErrorActionPreference = 'Stop'
function Read-Sha256([string]$Path) {
    $stream = [IO.File]::OpenRead($Path)
    $algorithm = [Security.Cryptography.SHA256]::Create()
    try { return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
    finally { $stream.Dispose(); $algorithm.Dispose() }
}
try {
    $projectRoot = Split-Path $PSScriptRoot
    $release = Join-Path $projectRoot 'artifacts/releases/windows'
    $nomination = Get-Content -LiteralPath (Join-Path $release 'active-preview.json') -Raw | ConvertFrom-Json
    $receiptPath = Join-Path $release 'build-manifest.json'
    if ((Read-Sha256 $receiptPath) -ne $nomination.receipt_sha256) { throw 'Receipt differs from explicitly nominated preview.' }
    $manifest = Get-Content -LiteralPath $receiptPath -Raw | ConvertFrom-Json
    if ($manifest.schema -ne 2 -or $manifest.source_commit -ne $nomination.source_commit) { throw 'Preview nomination identity mismatch.' }
    if ((Read-Sha256 (Join-Path $release 'MysteriumShore.exe')) -ne $manifest.sha256) { throw 'Installed EXE SHA256 does not match nominated build receipt.' }
    # The isolated worktree is authoritative for this nominated preview. Root may
    # belong to another worker and is not assumed to be the exporting source.
    $sourceRoot = [IO.Path]::GetFullPath($manifest.source_root)
    if (-not (Test-Path -LiteralPath $sourceRoot -PathType Container)) { throw 'Nominated source worktree is unavailable.' }
    if (-not $manifest.runtime_files -or -not $manifest.configuration_files) { throw 'Incomplete source receipt.' }
    foreach ($group in @($manifest.runtime_files, $manifest.configuration_files)) {
        foreach ($entry in $group.PSObject.Properties) {
            $path = [IO.Path]::GetFullPath((Join-Path $sourceRoot $entry.Name))
            if (-not $path.StartsWith($sourceRoot.TrimEnd('\')+'\', [StringComparison]::OrdinalIgnoreCase)) { throw 'Receipt path escapes nominated worktree.' }
            if (-not (Test-Path -LiteralPath $path) -or (Read-Sha256 $path) -ne $entry.Value) { throw "Nominated source changed: $($entry.Name)" }
        }
    }
    $roots = @('src','shaders','assets','scenes') | ForEach-Object { Join-Path $sourceRoot $_ }
    $runtime = @(Get-ChildItem -LiteralPath $roots -File -Recurse | Where-Object { $_.Extension -notin '.uid','.import' })
    if ($runtime.Count -ne $manifest.runtime_file_count) { throw 'Nominated runtime inventory changed.' }
    # Documentation descendants retain the original binary identity. Verify the
    # normal checkout independently against the installed-equivalent source map.
    $equivalence = Get-Content -LiteralPath (Join-Path $projectRoot 'docs/main_runtime_inventory.json') -Raw | ConvertFrom-Json
    if ($equivalence.exe_sha256 -ne $manifest.sha256) { throw 'Consolidated runtime targets a different EXE.' }
    foreach ($entry in $equivalence.files.PSObject.Properties) {
        $path = Join-Path $projectRoot $entry.Name
        if ($entry.Value.mode -eq 'lf-utf8') {
            $body = [IO.File]::ReadAllText($path).Replace("`r`n", "`n")
            $algorithm = [Security.Cryptography.SHA256]::Create()
            try { $hash = [BitConverter]::ToString($algorithm.ComputeHash([Text.Encoding]::UTF8.GetBytes($body))).Replace('-','').ToLowerInvariant() }
            finally { $algorithm.Dispose() }
        } else { $hash = Read-Sha256 $path }
        if ($hash -ne $entry.Value.sha256) { throw "Root differs from consolidated runtime: $($entry.Name)" }
    }
    $rootFiles = @(Get-ChildItem -LiteralPath (@('src','shaders','assets','scenes') | ForEach-Object { Join-Path $projectRoot $_ }) -File -Recurse | Where-Object { $_.Extension -notin '.uid','.import' })
    if ($rootFiles.Count -ne $equivalence.runtime_count) { throw 'Root runtime inventory changed.' }
    Write-Output "Root runtime equivalent to $($equivalence.runtime_source); installed producing identity verified."
    Write-Output "$($nomination.status): $($manifest.source_commit) SHA256=$($manifest.sha256)"
    Write-Output "Nominated source: $sourceRoot"
    exit 0
} catch {
    Write-Output $_.Exception.Message
    exit 1
}
