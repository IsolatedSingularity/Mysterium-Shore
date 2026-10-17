"""Create and verify a staged unaccepted EXE receipt without changing root install."""
from pathlib import Path
import hashlib, json, shutil, subprocess, sys

TASK = Path(__file__).resolve().parents[2]
ROOT = TASK.parents[1]
OUT = TASK/'artifacts/grounded-20261017'
STAGE = OUT/'staged'

def sha(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f,'sha256').hexdigest()

def dump(p,data):
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(data,indent=2)+'\n',encoding='utf-8')

def verify_frozen():
    frozen=json.loads((OUT/'runtime-frozen-sha256.json').read_text())
    assert all(sha(TASK/p)==h for p,h in frozen.items())
    return frozen

if sys.argv[1]=='prepare':
    runtime=verify_frozen()
    commit=subprocess.check_output(['git','rev-parse','HEAD'],cwd=TASK).decode().strip()
    identity={'source_commit':commit,'runtime_commit':commit,'base_commit':'b5b8683c48d13d78cbee163b2629e3824cdf872f','runtime':'r4b-grounded-weather-20261017','status':'REVIEW / UNACCEPTED / REVISE / NOT ROOT INSTALLED / R4 OPEN','runtime_inventory_sha256':hashlib.sha256(json.dumps(runtime,sort_keys=True,separators=(',',':')).encode()).hexdigest()}
    assert not (TASK/'build_identity.json').exists()
    dump(TASK/'build_identity.json',identity)
    configs={p:sha(TASK/p) for p in ['project.godot','export_presets.cfg','build_identity.json']}
    engine=ROOT/'.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
    template=ROOT/'.tools/godot/editor_data/export_templates/4.7.1.stable/windows_release_x86_64.exe'
    dump(STAGE/'preexport-manifest.json',{'schema':2,'source_root':str(TASK),'source_commit':commit,'runtime_commit':commit,'runtime_files':runtime,'runtime_file_count':len(runtime),'configuration_files':configs,'embedded_identity':identity,'embedded_identity_sha256':configs['build_identity.json'],'engine':{'path':str(engine),'sha256':sha(engine),'version':'4.7.1.stable.official.a13da4feb'},'export_template':{'path':str(template),'sha256':sha(template)},'status':identity['status']})
    print('Prepared exact producing source',commit,'runtime files',len(runtime))
elif sys.argv[1]=='finish':
    verify_frozen()
    m=json.loads((STAGE/'preexport-manifest.json').read_text())
    for p,h in {**m['runtime_files'],**m['configuration_files']}.items(): assert sha(TASK/p)==h,p
    pack=json.loads((OUT/'package-inventory.json').read_text())
    assert json.loads(pack['identity'])==m['embedded_identity']
    assert pack['files']['res://build_identity.json']==m['embedded_identity_sha256']
    assert 'res://assets/models/old_b_integrated/fixtures.json' in pack['files']
    assert not any(p.startswith(('res://tests/','res://docs/','res://tools/','res://artifacts/','res://art_source/')) for p in pack['files'])
    exe=TASK/'artifacts/releases/windows/MysteriumShore.exe'
    m['sha256']=sha(exe);m['package_resource_count']=len(pack['files'])
    shutil.copy2(exe,STAGE/'MysteriumShore.exe')
    dump(STAGE/'build-manifest.json',m)
    dump(STAGE/'active-preview.json',{'source_commit':m['source_commit'],'receipt_sha256':sha(STAGE/'build-manifest.json'),'status':m['status']})
    (STAGE/'Verify-Staged.ps1').write_text('''$ErrorActionPreference='Stop'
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
   if (-not $p.StartsWith($source.TrimEnd('\\')+'\\',[StringComparison]::OrdinalIgnoreCase)) { throw 'Receipt escapes source root.' }
   if ((Read-Sha256 $p) -ne $e.Value) { throw "Staged source changed: $($e.Name)" }
  }
 }
 $files=@(Get-ChildItem -LiteralPath (@('src','shaders','assets','scenes') | ForEach-Object { Join-Path $source $_ }) -File -Recurse | Where-Object { $_.Extension -notin '.uid','.import' })
 if ($files.Count -ne $m.runtime_file_count) { throw 'Staged runtime inventory changed.' }
 Write-Output "$($nom.status): $($m.source_commit) SHA256=$($m.sha256)"
 exit 0
} catch { Write-Output $_.Exception.Message; exit 1 }
''',encoding='utf-8')
    (STAGE/'Launch_Staged_Review.bat').write_text('@echo off\nsetlocal\npowershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Verify-Staged.ps1"\nif errorlevel 1 exit /b 1\n"%~dp0MysteriumShore.exe" --log-file "%~dp0review-launch.log" --fullscreen %*\nexit /b %ERRORLEVEL%\n')
    print('Staged EXE verified:',m['sha256'])
