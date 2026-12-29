from pathlib import Path
import hashlib,json,subprocess,sys,os
TASK=Path(__file__).resolve().parents[2]
ROOT=TASK.parents[1]
OUT=TASK/'artifacts/reconciliation'
OUT.mkdir(parents=True,exist_ok=True)
def sha(p):
 with p.open('rb') as f:return hashlib.file_digest(f,'sha256').hexdigest()
def git(*a,cwd=ROOT):return subprocess.check_output(['git',*a],cwd=cwd,stderr=subprocess.PIPE).decode('utf-8').strip()
def dump(p,v):p.parent.mkdir(parents=True,exist_ok=True);p.write_text(json.dumps(v,indent=2)+'\n',encoding='utf-8')
def snapshot():
 paths={ROOT/p for p in json.loads((ROOT/'artifacts/storage-cleanup-20261016/protected-before.json').read_text())}
 paths.update(ROOT/p for p in git('ls-files','--others','--exclude-standard').splitlines())
 paths.update(ROOT/p for p in ['Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','docs/main_runtime_inventory.json','build_identity.json'])
 for a in json.loads((ROOT/'artifacts/storage-cleanup-20261016/logs.json').read_text()):paths.add(Path(a['archive']))
 for base in [ROOT/'artifacts/root-r5a-geometry-install-20261017/rollback',ROOT/'artifacts/root-r5a-install-20261017/rollback']:
  paths.update(p for p in base.rglob('*') if p.is_file())
 horror=ROOT.parent/'Horror Audio'
 for base,dirs,files in os.walk(horror):
  dirs[:]=[d for d in dirs if d not in ['.git','.venv','__pycache__']]
  paths.update(Path(base)/f for f in files)
 states={}
 for line in git('worktree','list','--porcelain').splitlines():
  if not line.startswith('worktree '):continue
  path=Path(line[9:])
  if path==TASK:continue
  untracked=git('ls-files','--others','--exclude-standard',cwd=path).splitlines()
  states[str(path)]={'head':git('rev-parse','HEAD',cwd=path),'branch':git('rev-parse','--abbrev-ref','HEAD',cwd=path),'status':git('status','--porcelain=v1','-uall',cwd=path),'tracked_diff_sha256':hashlib.sha256(subprocess.check_output(['git','diff','HEAD','--binary'],cwd=path,stderr=subprocess.PIPE)).hexdigest(),'untracked':{f:sha(path/f) for f in untracked if (path/f).is_file()}}
 return {'protected':{str(p):sha(p) for p in sorted(paths) if p.is_file()},'worktrees':states,'root_head':git('rev-parse','HEAD'),'horror_head':git('rev-parse','HEAD',cwd=horror),'horror_status':git('status','--porcelain=v1','-uall',cwd=horror)}
if __name__=='__main__':
 mode=sys.argv[1] if len(sys.argv)>1 else 'before'
 snap=snapshot();target=OUT/('preservation-'+mode+'.json')
 if mode=='before':
  assert not target.exists(),'Never overwrite original preservation baseline'
  dump(target,snap)
 else:
  original=json.loads((OUT/'preservation-before.json').read_text())
  differences=[key for key in original if snap.get(key)!=original[key]]
  dump(target,{'unchanged':not differences,'different_groups':differences,'snapshot':snap})
  assert not differences,differences
 print(mode,'protected',len(snap['protected']),'worktrees',len(snap['worktrees']),'root',snap['root_head'])
