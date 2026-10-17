"""Exact-source review build and preservation for the 17 October rain continuation."""
from pathlib import Path
import hashlib, json, shutil, subprocess, sys

TASK = Path(__file__).resolve().parents[2]
ROOT = TASK.parents[1]
OLD = ROOT / 'artifacts/r4-b-grounded-weather-20261017'
RAW = TASK / 'artifacts/rain-response-20261017'
STAGE = RAW / 'staged'
PACKET = TASK / 'docs/reviews/r4-b-rain-response-20261017'

def sha(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def dump(p, value):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(value, indent=2)+'\n', encoding='utf-8')

def git(*args, cwd=TASK):
    return subprocess.check_output(['git', *args], cwd=cwd).decode().strip()

def runtime():
    return {p.relative_to(TASK).as_posix(): sha(p)
            for folder in ['src', 'shaders', 'assets', 'scenes']
            for p in sorted((TASK/folder).rglob('*'))
            if p.is_file() and p.suffix not in ['.import', '.uid']}

def snapshot():
    assert not (RAW/'before.json').exists(), 'Preservation snapshot is immutable'
    prior = json.loads((OLD/'artifacts/grounded-20261017/preservation-before.json').read_text())
    for p, h in prior['protected_current'].items():
        assert sha(ROOT/p) == h, p
    for a in prior['archives']:
        assert sha(Path(a['archive'])) == a['archive_sha256']
    back = OLD/'artifacts/grounded-20261017/rollback'
    rollback = json.loads((back/'SHA256SUMS.json').read_text())
    for p, h in rollback.items():
        assert sha(back/p) == h, p
    owner = {p: sha(ROOT/p) for p in git('ls-files', '--others', '--exclude-standard', cwd=ROOT).splitlines()}
    changed = git('diff', '--name-only', 'b5b8683', '--', 'src', 'shaders').splitlines()
    paths = changed + ['Launch_Mysterium_Shore.bat', 'tools/Verify-InstalledBuild.ps1',
                      'docs/main_runtime_inventory.json', 'artifacts/releases/windows/MysteriumShore.exe',
                      'artifacts/releases/windows/build-manifest.json', 'artifacts/releases/windows/active-preview.json']
    copies = {}
    for p in paths:
        if (ROOT/p).is_file():
            dest=RAW/'pre-promotion'/p
            dest.parent.mkdir(parents=True,exist_ok=True)
            shutil.copy2(ROOT/p,dest)
            copies[p]=sha(dest)
    dump(RAW/'before.json', {'root_head':git('rev-parse','HEAD',cwd=ROOT),
         'root_status':git('status','--porcelain=v1','-uall',cwd=ROOT), 'root_untracked':owner,
         'protected':prior['protected_current'], 'archives':prior['archives'],
         'independent_rollback':str(back), 'rollback_entries':len(rollback),
         'pre_promotion_copies':copies})
    print('Preserved',len(prior['protected_current']),'originals;',len(rollback),'rollback entries verified')

def prepare():
    assert not git('diff','--name-only','HEAD','--','src','shaders','project.godot','export_presets.cfg')
    commit=git('rev-parse','HEAD')
    files=runtime()
    identity={'source_commit':commit,'runtime_commit':commit,'base_commit':'f345b0577ee0f5c9289d3b60e58f8e8c93b49ad7',
              'runtime':'r4b-rain-response-20261017','status':'PLAYABLE REVIEW / ART UNACCEPTED / R4 OPEN',
              'runtime_inventory_sha256':hashlib.sha256(json.dumps(files,sort_keys=True,separators=(',',':')).encode()).hexdigest()}
    assert not (TASK/'build_identity.json').exists()
    dump(TASK/'build_identity.json',identity)
    engine=ROOT/'.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
    template=ROOT/'.tools/godot/editor_data/export_templates/4.7.1.stable/windows_release_x86_64.exe'
    m={'schema':2,'source_root':str(TASK),'source_commit':commit,'runtime_commit':commit,
       'runtime_files':files,'runtime_file_count':len(files),
       'configuration_files':{p:sha(TASK/p) for p in ['project.godot','export_presets.cfg','build_identity.json']},
       'embedded_identity':identity,'embedded_identity_sha256':sha(TASK/'build_identity.json'),
       'engine':{'path':str(engine),'sha256':sha(engine),'version':'4.7.1.stable.official.a13da4feb'},
       'export_template':{'path':str(template),'sha256':sha(template)},'status':identity['status']}
    dump(STAGE/'preexport-manifest.json',m)
    print('Frozen',commit,len(files),'runtime files')

def finish():
    m=json.loads((STAGE/'preexport-manifest.json').read_text())
    assert runtime()==m['runtime_files']
    for p,h in m['configuration_files'].items(): assert sha(TASK/p)==h,p
    pack=json.loads((RAW/'package-inventory.json').read_text())
    assert json.loads(pack['identity'])==m['embedded_identity']
    assert pack['files']['res://build_identity.json']==m['embedded_identity_sha256']
    assert 'res://assets/models/old_b_integrated/fixtures.json' in pack['files']
    assert not any(p.startswith(('res://tests/','res://docs/','res://tools/','res://artifacts/','res://art_source/')) for p in pack['files'])
    exe=TASK/'artifacts/releases/windows/MysteriumShore.exe'
    m['sha256']=sha(exe);m['package_resource_count']=len(pack['files'])
    shutil.copy2(exe,STAGE/'MysteriumShore.exe')
    dump(STAGE/'build-manifest.json',m)
    dump(STAGE/'active-preview.json',{'source_commit':m['source_commit'],'receipt_sha256':sha(STAGE/'build-manifest.json'),'status':m['status']})
    for name in ['Verify-Staged.ps1','Launch_Staged_Review.bat']:
        shutil.copy2(OLD/'artifacts/grounded-20261017/staged'/name,STAGE/name)
    text_extensions={'.gd','.gdshader','.gdshaderinc','.tscn','.tres','.json','.md','.txt','.csv','.cfg','.svg'}
    files={}
    for p in m['runtime_files']:
        data=(TASK/p).read_bytes()
        mode='bytes'
        if Path(p).suffix in text_extensions:
            data=data.decode('utf-8-sig').replace('\r\n','\n').encode();mode='lf-utf8'
        files[p]={'mode':mode,'sha256':hashlib.sha256(data).hexdigest()}
    dump(TASK/'docs/main_runtime_inventory.json',{'runtime_source':m['source_commit'],'original_producing_identity':m['embedded_identity'],
        'exe_sha256':m['sha256'],'runtime_count':len(files),'files':files})
    dump(PACKET/'evidence/build-manifest.json',m)
    print('Staged',m['sha256'])

def promote():
    m=json.loads((STAGE/'build-manifest.json').read_text())
    assert runtime()==m['runtime_files']
    assert not git('diff','--name-only',cwd=ROOT), 'Root must match the committed integration'
    assert git('rev-parse','HEAD',cwd=ROOT)==git('rev-parse','HEAD'), 'Fast-forward local main first'
    old=json.loads((RAW/'before.json').read_text())
    for p,h in old['root_untracked'].items(): assert sha(ROOT/p)==h,p
    for p in ['MysteriumShore.exe','build-manifest.json','active-preview.json']:
        shutil.copy2(STAGE/p,ROOT/'artifacts/releases/windows'/p)
    print('Promoted exact reviewed EXE and receipt; root verifier must now pass')

def verify_after():
    old=json.loads((RAW/'before.json').read_text())
    permitted={'Launch_Mysterium_Shore.bat','artifacts/releases/windows/MysteriumShore.exe',
               'artifacts/releases/windows/build-manifest.json',
               'artifacts/releases/windows/active-preview.json'}
    changed=[p for p,h in old['protected'].items() if sha(ROOT/p)!=h]
    assert set(changed)<=permitted,changed
    assert (ROOT/'Launch_Mysterium_Shore.bat').read_text()==(TASK/'Launch_Mysterium_Shore.bat').read_text()
    for p,h in old['root_untracked'].items(): assert sha(ROOT/p)==h,p
    for p,h in old['pre_promotion_copies'].items(): assert sha(RAW/'pre-promotion'/p)==h,p
    for a in old['archives']: assert sha(Path(a['archive']))==a['archive_sha256']
    back=Path(old['independent_rollback'])
    rollback=json.loads((back/'SHA256SUMS.json').read_text())
    for p,h in rollback.items(): assert sha(back/p)==h,p
    m=json.loads((STAGE/'build-manifest.json').read_text())
    assert runtime()==m['runtime_files']
    for p in ['MysteriumShore.exe','build-manifest.json','active-preview.json']:
        assert sha(ROOT/'artifacts/releases/windows'/p)==sha(STAGE/p),p
    owners=json.loads((ROOT/'artifacts/unified-playable-20261016/preserved-owners.json').read_text())
    for p in owners:
        assert git('show','f345b05:'+p)==git('show','HEAD:'+p),p
    dump(RAW/'preservation-after.json',{'protected_before':len(old['protected']),
        'unchanged_protected':len(old['protected'])-len(changed),'authorized_replacements':changed,
        'root_untracked_verified':len(old['root_untracked']),'pre_promotion_copies_verified':len(old['pre_promotion_copies']),
        'historical_archives_verified':len(old['archives']),'rollback_entries_verified':len(rollback),
        'preserved_source_owners_verified':len(owners),'runtime_files_verified':len(m['runtime_files']),
        'installed_source':m['source_commit'],'installed_sha256':m['sha256'],
        'root_head':git('rev-parse','HEAD',cwd=ROOT),'Horror_Audio':'No writes or cleanup.',
        'limits':'Root source and installation intentionally advance. Prior evidence/rollbacks are retained; no other worktree was edited.'})
    print('Preservation and exact installed/staged identity verified')

if __name__=='__main__':
    {'snapshot':snapshot,'prepare':prepare,'finish':finish,'promote':promote,'verify-after':verify_after}[sys.argv[1]]()
