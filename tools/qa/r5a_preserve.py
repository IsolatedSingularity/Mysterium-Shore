"""Read-only owner audit and independent installed rollback for R5-A."""
from pathlib import Path
import hashlib, json, shutil, subprocess

TASK = Path(__file__).resolve().parents[2]
ROOT = TASK.parents[1]
OUT = TASK / 'artifacts/r5a'
def sha(p):
    with p.open('rb') as f:
        return hashlib.file_digest(f, 'sha256').hexdigest()
def git(*args, cwd=ROOT):
    return subprocess.check_output(['git', *args], cwd=cwd).decode().strip()
def dump(p, data):
    p.parent.mkdir(parents=True, exist_ok=True)
    p.write_text(json.dumps(data, indent=2)+'\n', encoding='utf-8')

if __name__ == '__main__':
    before = OUT/'preservation-before.json'
    if before.exists():
        d=json.loads(before.read_text())
        errors=[p for p,h in d['protected'].items() if not Path(p).is_file() or sha(Path(p))!=h]
        dump(OUT/'preservation-after.json', {'unchanged':not errors,'errors':errors,'count':len(d['protected']), 'root_head':git('rev-parse','HEAD'), 'root_status':git('status','--porcelain=v1','-uall')})
        assert not errors, errors
        print('PRESERVATION_PASS',len(d['protected']))
    else:
        historical=json.loads((ROOT/'artifacts/storage-cleanup-20261016/protected-before.json').read_text())
        untracked=git('ls-files','--others','--exclude-standard').splitlines()
        paths={ROOT/p for p in list(historical)+untracked}
        paths.update(ROOT/p for p in ['Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','docs/main_runtime_inventory.json','artifacts/releases/windows/MysteriumShore.exe','artifacts/releases/windows/build-manifest.json','artifacts/releases/windows/active-preview.json'])
        archives=json.loads((ROOT/'artifacts/storage-cleanup-20261016/logs.json').read_text())
        for a in archives:
            assert sha(Path(a['archive']))==a['archive_sha256']
            paths.add(Path(a['archive']))
        protected={str(p):sha(p) for p in sorted(paths)}
        back=OUT/'rollback'
        for p in ['Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','docs/main_runtime_inventory.json','artifacts/releases/windows/MysteriumShore.exe','artifacts/releases/windows/build-manifest.json','artifacts/releases/windows/active-preview.json']:
            dest=back/p; dest.parent.mkdir(parents=True,exist_ok=True); shutil.copy2(ROOT/p,dest)
        states={}
        for line in git('worktree','list','--porcelain').splitlines():
            if line.startswith('worktree '):
                path=line[9:]
                result=subprocess.run(['git','status','--porcelain=v1','-uall'],cwd=path,capture_output=True,text=True)
                states[path]={'head':git('rev-parse','HEAD',cwd=path),'status':result.stdout,'error':result.stderr,'exit':result.returncode}
        receipt=json.loads((ROOT/'artifacts/releases/windows/build-manifest.json').read_text())
        dump(before,{'root_head':git('rev-parse','HEAD'),'root_status':git('status','--porcelain=v1','-uall'),'historical_protected_count':len(historical),'protected':protected,'archives':archives,'worktrees':states,'installed_source':receipt['source_commit'],'installed_sha256':receipt['sha256']})
        print('PRESERVED',len(protected),'historical',len(historical),'worktrees',len(states))
