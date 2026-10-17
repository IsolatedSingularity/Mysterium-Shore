from pathlib import Path
import subprocess, hashlib, json, gzip, shutil, re
W=Path(__file__).resolve().parents[3]; R=W.parent.parent; O=Path(__file__).parent
def sha(p):
    h=hashlib.sha256()
    with p.open('rb') as f:
        for b in iter(lambda:f.read(1048576),b''):h.update(b)
    return h.hexdigest()
def git(*a,cwd=W):return subprocess.check_output(['git',*a],cwd=cwd).decode().strip()
saved={}
for row in git('status','--porcelain=v1','-z').split('\0'):
    if not row:continue
    name=row[3:]; p=W/name
    if p.is_file():
        dest=O/'recovery'/name;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest);saved[name]=sha(p)
expected=json.loads((R/'artifacts/storage-cleanup-20261016/protected-before.json').read_text())
archives=json.loads((R/'artifacts/storage-cleanup-20261016/logs.json').read_text())
installed={n:sha(R/n) for n in ['Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','artifacts/releases/windows/MysteriumShore.exe','artifacts/releases/windows/build-manifest.json','artifacts/releases/windows/active-preview.json']}
report={'head':git('rev-parse','HEAD'),'root_head':git('rev-parse','HEAD',cwd=R),'root_status':git('status','--porcelain=v1',cwd=R),'task_status':git('status','--porcelain=v1'),'worktrees':git('worktree','list','--porcelain'),'saved':saved,'installed':installed,'protected_count':len(expected),'protected_mismatches':[p for p,h in expected.items() if not (R/p).is_file() or sha(R/p)!=h],'archive_count':len(archives),'archive_mismatches':[x['archive'] for x in archives if sha(Path(x['archive']))!=x['archive_sha256']]}
(O/'before.json').write_text(json.dumps(report,indent=2))
d=json.loads(gzip.decompress((W/'docs/reviews/r4-b-startup-repair-20261016/evidence/continuous-route-result.json.gz').read_bytes()))
elapsed=0;spikes=[]
for i,row in enumerate(d['frames']):
    elapsed+=row[1]
    if row[1]>33.3:spikes.append({'index':i,'elapsed_s':elapsed/1000,'row':row,'neighbors':d['frames'][max(0,i-2):i+3]})
(O/'historical-spikes.json').write_text(json.dumps(spikes,indent=2))
print(json.dumps({k:report[k] for k in ['head','root_head','protected_count','protected_mismatches','archive_count','archive_mismatches','installed']},indent=2));print(json.dumps(spikes,indent=2))
