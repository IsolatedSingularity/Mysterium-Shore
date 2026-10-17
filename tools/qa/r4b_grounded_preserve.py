"""Preserve the current installed review build and owner files before this pass."""
from pathlib import Path
import hashlib, json, shutil, subprocess

TASK = Path(__file__).resolve().parents[2]
ROOT = TASK.parents[1]
OUT = TASK / 'artifacts/grounded-20261017'
BACK = OUT / 'rollback'

def sha(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()

def dump(p, data):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(data, indent=2) + '\n', encoding='utf-8')

assert not (OUT/'preservation-before.json').exists(), 'Completed preservation is immutable.'
# Godot scans generated directories despite Git ignores. Exclude copied import
# metadata before editor/export scans can rewrite a rollback snapshot.
ignore=TASK/'artifacts/.gdignore'
if not ignore.exists(): ignore.write_text('# Generated evidence and immutable rollback snapshots.\n')
protected = json.loads((ROOT/'artifacts/storage-cleanup-20261016/protected-before.json').read_text())
previous = {p.replace('\\','/'):h for p,h in json.loads((ROOT/'artifacts/unified-playable-20261016/promotion.json').read_text())['updated'].items()}
current = {p: sha(ROOT/p) for p in protected}
assert all(h == protected[p] or h == previous.get(p) for p,h in current.items())
for p in list(protected) + ['tools/Verify-InstalledBuild.ps1','docs/main_runtime_inventory.json']:
    dest = BACK/p
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists():
        assert sha(dest) == sha(ROOT/p), p
    else:
        shutil.copy2(ROOT/p, dest)
receipt = json.loads((ROOT/'artifacts/releases/windows/build-manifest.json').read_text())
source = Path(receipt['source_root'])
for p,h in {**receipt['runtime_files'], **receipt['configuration_files']}.items():
    assert sha(source/p) == h, p
    dest = BACK/'nominated-source'/p
    dest.parent.mkdir(parents=True, exist_ok=True)
    if dest.exists():
        assert sha(dest) == h, p
    else:
        shutil.copy2(source/p, dest)
archives = json.loads((ROOT/'artifacts/storage-cleanup-20261016/logs.json').read_text())
assert all(sha(Path(a['archive'])) == a['archive_sha256'] for a in archives)
status = subprocess.check_output(['git','status','--porcelain=v1','-uall'], cwd=ROOT).decode()
untracked = subprocess.check_output(['git','ls-files','--others','--exclude-standard'],cwd=ROOT).decode().splitlines()
owner = {p:sha(ROOT/p) for p in untracked}
worktrees = subprocess.check_output(['git','worktree','list','--porcelain'],cwd=ROOT).decode()
states = {}
for line in worktrees.splitlines():
    if line.startswith('worktree '):
        path = line[9:]
        result = subprocess.run(['git','status','--porcelain=v1','-uall'],cwd=path,capture_output=True)
        states[path] = {'exit':result.returncode,'status':result.stdout.decode(),'error':result.stderr.decode()}
dump(OUT/'preservation-before.json', {'protected_count':len(protected),'protected_current':current,'archives':archives,'root_status':status,'root_untracked':owner,'worktrees':states,'installed_source':receipt['source_commit'],'installed_sha256':receipt['sha256']})
dump(BACK/'SHA256SUMS.json', {p.relative_to(BACK).as_posix():sha(p) for p in BACK.rglob('*') if p.is_file()})
print('Preserved',len(protected),'protected files, complete installed source, receipts, verifier, root inventory and both archives; other worktrees recorded.')
