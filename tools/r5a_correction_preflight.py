"""Read-only preservation inventory of original worktrees and inspection frames."""
import hashlib, json, subprocess
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]
REPO = ROOT.parents[1]
OUT = ROOT / 'artifacts/r5a-correction'
OUT.mkdir(parents=True, exist_ok=True)
(ROOT / 'artifacts/.gdignore').touch()
records = []
trees = subprocess.check_output(['git','worktree','list','--porcelain'], cwd=REPO, text=True)
for line in trees.splitlines():
    if not line.startswith('worktree '): continue
    folder = Path(line[9:])
    if folder == ROOT: continue
    probe = subprocess.run(['git','status','--porcelain','-z','--untracked-files=all'],cwd=folder,capture_output=True)
    if probe.returncode:
        records.append({'path':str(folder),'unavailable':probe.stderr.decode()})
        continue
    status = probe.stdout.decode().split('\0')
    for entry in status:
        if not entry: continue
        file = folder / entry[3:]
        if file.is_file():
            records.append({'path':str(file),'status':entry[:2], 'sha256':hashlib.sha256(file.read_bytes()).hexdigest()})
(OUT/'preservation.json').write_text(json.dumps(records,indent=2))
for clip in ['amber-near','ascent-return']:
    source=ROOT/'docs/reviews/r5a-completion-20261023/evidence'/f'{clip}.mp4'
    subprocess.run(['ffmpeg','-hide_banner','-loglevel','error','-i',str(source),'-vf','fps=1','-frames:v','5',str(OUT/f'prior-{clip}-%02d.png')],check=True)
print(f'PRESERVED_INVENTORY {len(records)} dirty/untracked owner files')
