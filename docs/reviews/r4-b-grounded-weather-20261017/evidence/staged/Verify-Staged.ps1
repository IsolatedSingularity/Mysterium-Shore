$ErrorActionPreference='Stop'
function Read-Sha256([string]$Path) {
 $stream=[IO.File]::OpenRead($Path)
 $algorithm=[Security.Cryptography.SHA256]::Create()
 try { return [BitConverter]::ToString($algorithm.ComputeHash($stream)).Replace('-','').ToLowerInvariant() }
 finally { $stream.Dispose();$algorithm.Dispose() }
}
try {
 $nom=Get-Content -LiteralPath (Join-Path $PSScriptRoot 'active-preview.json') -Raw | ConvertFrom-Json
 $receipt=Join-Path $PSScriptRoot 'build-manifest.json'
 if ((Read-Sha256 $receipt) -ne $nom.receipt_sha256) { throw 'Staged receipt differs from nomination.' }
 $m=Get-Content -LiteralPath $receipt -Raw | ConvertFrom-Json
 if ($m.schema -ne 2 -or $m.source_commit -ne $nom.source_commit) { throw 'Source identity mismatch.' }
 if ((Read-Sha256 (Join-Path $PSScriptRoot 'MysteriumShore.exe')) -ne $m.sha256) { throw 'Staged EXE hash mismatch.' }
 $source=[IO.Path]::GetFullPath($m.source_root)
 foreach ($group in @($m.runtime_files,$m.configuration_files)) {
  foreach ($e in $group.PSObject.Properties) {
   $p=[IO.Path]::GetFullPath((Join-Path $source $e.Name))
   if (-not $p.StartsWith($source.TrimEnd('\')+'\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Receipt escapes source root.' }
   if ((Read-Sha256 $p) -ne $e.Value) { throw "Staged source changed: $($e.Name)" }
  }
 }
 $files=@(Get-ChildItem -LiteralPath (@('src','shaders','assets','scenes') | ForEach-Object { Join-Path $source $_ }) -File -Recurse | Where-Object { $_.Extension -notin '.uid','.import' })
 if ($files.Count -ne $m.runtime_file_count) { throw 'Staged runtime inventory changed.' }
 Write-Output "$($nom.status): $($m.source_commit) SHA256=$($m.sha256)"
 exit 0
} catch { Write-Output $_.Exception.Message; exit 1 }
