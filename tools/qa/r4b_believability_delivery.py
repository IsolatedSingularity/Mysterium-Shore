"""Separate REVIEW staging only. Never promote or modify the root installation."""
from pathlib import Path
import hashlib,json,shutil,subprocess,sys

TASK=Path(__file__).resolve().parents[2]
ROOT=TASK.parents[1]
RAW=TASK/'artifacts/believability'
STAGE=RAW/'staged'
PACKET=TASK/'docs/reviews/r4-b-believability-20261017'
BASE='940e745df781c57dcda8ae7674837a230cf96981'

def sha(p):
    with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def dump(p,d):
    p.parent.mkdir(parents=True,exist_ok=True)
    p.write_text(json.dumps(d,indent=2)+'\n',encoding='utf-8')
def git(*args,cwd=TASK):
    return subprocess.check_output(['git',*args],cwd=cwd).decode().strip()
def runtime():
    return {p.relative_to(TASK).as_posix():sha(p) for folder in ['src','shaders','assets','scenes']
            for p in sorted((TASK/folder).rglob('*')) if p.is_file() and p.suffix not in ['.uid','.import']}
def prepare():
    assert not git('diff','--name-only','HEAD','--','src','shaders','project.godot','export_presets.cfg')
    commit=git('rev-parse','HEAD');files=runtime()
    identity={'source_commit':commit,'runtime_commit':commit,'base_commit':BASE,
       'runtime':'r4b-environmental-believability-20261017','status':'REVIEW / ART UNACCEPTED / R4 OPEN',
       'runtime_inventory_sha256':hashlib.sha256(json.dumps(files,sort_keys=True,separators=(',',':')).encode()).hexdigest()}
    assert not (TASK/'build_identity.json').exists()
    dump(TASK/'build_identity.json',identity)
    engine=ROOT/'.tools/godot/Godot_v4.7.1-stable_win64_console.exe'
    template=ROOT/'.tools/godot/editor_data/export_templates/4.7.1.stable/windows_release_x86_64.exe'
    dump(STAGE/'preexport-manifest.json',{'schema':2,'source_root':str(TASK),'source_commit':commit,'runtime_commit':commit,
      'runtime_files':files,'runtime_file_count':len(files),
      'configuration_files':{p:sha(TASK/p) for p in ['project.godot','export_presets.cfg','build_identity.json']},
      'embedded_identity':identity,'embedded_identity_sha256':sha(TASK/'build_identity.json'),
      'engine':{'path':str(engine),'sha256':sha(engine),'version':'4.7.1.stable.official.a13da4feb'},
      'export_template':{'path':str(template),'sha256':sha(template)},'status':identity['status']})
    print('Frozen runtime',commit,len(files))
def finish():
    m=json.loads((STAGE/'preexport-manifest.json').read_text())
    assert runtime()==m['runtime_files']
    for p,h in m['configuration_files'].items():assert sha(TASK/p)==h,p
    pack=json.loads((RAW/'package-inventory.json').read_text())
    assert json.loads(pack['identity'])==m['embedded_identity']
    assert pack['files']['res://build_identity.json']==m['embedded_identity_sha256']
    assert 'res://assets/models/old_b_integrated/fixtures.json' in pack['files']
    assert not any(p.startswith(('res://tests/','res://docs/','res://tools/','res://artifacts/','res://art_source/')) for p in pack['files'])
    for p in (TASK/'assets/audio/weather/materials').glob('*.ogg'):
        assert 'res://'+p.relative_to(TASK).as_posix()+'.import' in pack['files'],p
    m['sha256']=sha(STAGE/'MysteriumShore.exe');m['package_resource_count']=len(pack['files'])
    dump(STAGE/'build-manifest.json',m)
    dump(STAGE/'active-preview.json',{'source_commit':m['source_commit'],'receipt_sha256':sha(STAGE/'build-manifest.json'),'status':m['status']})
    previous=ROOT/'artifacts/r4-b-grounded-weather-20261017/artifacts/grounded-20261017/staged'
    for name in ['Verify-Staged.ps1','Launch_Staged_Review.bat']:shutil.copy2(previous/name,STAGE/name)
    dump(PACKET/'evidence/build-manifest.json',m)
    shutil.copy2(RAW/'package-inventory.json',PACKET/'evidence/package-inventory.json')
    print('Staged exact embedded identity',m['sha256'])
def preserve():
    old=json.loads((PACKET/'evidence/baseline-identity.json').read_text())
    for p,h in old['protected'].items():assert sha(ROOT/p)==h,p
    assert git('rev-parse','HEAD',cwd=ROOT)==old['head']
    prior=json.loads((ROOT/'artifacts/r4-b-grounded-weather-20261017/artifacts/grounded-20261017/preservation-before.json').read_text())
    for a in prior['archives']:assert sha(Path(a['archive']))==a['archive_sha256']
    back=ROOT/'artifacts/r4-b-grounded-weather-20261017/artifacts/grounded-20261017/rollback'
    rollback=json.loads((back/'SHA256SUMS.json').read_text())
    for p,h in rollback.items():assert sha(back/p)==h,p
    owners=json.loads((ROOT/'artifacts/unified-playable-20261016/preserved-owners.json').read_text())
    for p in owners:assert git('show',BASE+':'+p)==git('show','HEAD:'+p),p
    dump(PACKET/'evidence/preservation.json',{'root_head':old['head'],'root_protected_unchanged':len(old['protected']),
       'historical_archives_verified':len(prior['archives']),'rollback_path':str(back),'rollback_entries_verified':len(rollback),
       'source_owners_verified':len(owners),'root_status':git('status','--porcelain=v1','-uall',cwd=ROOT),
       'Horror_Audio':'No reads of its large asset collection, writes or cleanup.','root_installation':'Unchanged; no promotion.',
       'limits':'Root tracked/explicit protected and preexisting untracked files rehashed. Other worktrees were not edited or reset. Historical archives rehashed without extraction.'})
    print('Preserved',len(old['protected']),'root files;',len(rollback),'rollback entries;',len(prior['archives']),'archives')
if __name__=='__main__':{'prepare':prepare,'finish':finish,'preserve':preserve}[sys.argv[1]]()
