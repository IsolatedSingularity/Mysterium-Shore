"""Preserve ownership and installed identities before the user-directed revision."""
import hashlib, json, subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
REPO=ROOT.parents[1]
OUT=ROOT/'artifacts/r5a-final'
OUT.mkdir(parents=True,exist_ok=True)
records=[]
trees=subprocess.check_output(['git','worktree','list','--porcelain'],cwd=ROOT,text=True)
for line in trees.splitlines():
    if not line.startswith('worktree '):continue
    folder=Path(line[9:])
    if not folder.is_dir():
        records.append({'path':str(folder),'unavailable':True});continue
    result=subprocess.run(['git','status','--porcelain','-z','--untracked-files=all'],cwd=folder,capture_output=True)
    for entry in result.stdout.decode().split('\0'):
        if not entry:continue
        f=folder/entry[3:]
        if f.is_file() and folder!=ROOT:
            records.append({'path':str(f),'status':entry[:2],'sha256':hashlib.sha256(f.read_bytes()).hexdigest()})
for f in [REPO/'Launch_Mysterium_Shore.bat', *[REPO/'artifacts/releases/windows'/n for n in ['MysteriumShore.exe','active-preview.json','build-manifest.json']],REPO/'docs/main_runtime_inventory.json']:
    records.append({'path':str(f),'installed':True,'sha256':hashlib.sha256(f.read_bytes()).hexdigest()})
(OUT/'preservation.json').write_text(json.dumps(records,indent=2))
(OUT/'worktrees.txt').write_text(trees)
print('Preserved',len(records),'ownership/installation hashes')
