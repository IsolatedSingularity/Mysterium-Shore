from pathlib import Path
import json,hashlib,subprocess
R=Path(__file__).resolve().parents[2];P=R/'docs/reviews/old-b-integrated-20261015';main=R.parents[1]
def git(path,*args):return subprocess.check_output(['git',*args],cwd=path).decode().strip()
old=json.load(open(P/'preservation-start.json'));out={}
for path,previous in old.items():
 root=Path(path);changed=[p for p,digest in previous['files'].items() if not (root/p).is_file() or hashlib.sha256((root/p).read_bytes()).hexdigest()!=digest]
 out[path]=dict(head=git(root,'rev-parse','HEAD'),head_same=git(root,'rev-parse','HEAD')==previous['head'],status_same=git(root,'status','--porcelain')==previous['status'].strip(),checked_files=len(previous['files']),changed_or_missing=changed)
(P/'preservation-final.json').write_text(json.dumps(out,indent=2));assert all(x['head_same'] and x['status_same'] and not x['changed_or_missing'] for x in out.values())
release=main/'artifacts/releases/windows';m=json.load(open(release/'build-manifest.json',encoding='utf-8-sig'));sha=hashlib.sha256((release/'MysteriumShore.exe').read_bytes()).hexdigest();assert sha.lower()==m['sha256'].lower()
(P/'installed-identity.json').write_text(json.dumps(dict(source_commit=m['source_commit'],sha256=sha,manifest_sha256=hashlib.sha256((release/'build-manifest.json').read_bytes()).hexdigest(),launcher=str(main/'Launch_Mysterium_Shore.bat'),exe=str(release/'MysteriumShore.exe'),runtime=m['runtime'],candidate_installed=False,nomination='NONE: candidate blocked by visual/access gate; existing V1 remains installed, not represented as the new candidate.'),indent=2))
remote=git(main,'ls-remote','--heads','origin')
(P/'refs.json').write_text(json.dumps(dict(remote_heads=remote.splitlines(),local_refs=git(main,'for-each-ref','--format=%(refname) %(objectname)','refs/heads','refs/remotes').splitlines(),worktrees=git(main,'worktree','list','--porcelain'),candidate_branch=git(R,'branch','--show-current'),candidate_base='0f9abe18382e8dddfcb8797fe3d00d478895b8cd',authority='eadb468ed01eb3d83a95e93fc6545b1b43d13392'),indent=2))
# The global validator fails on an untouched pre-existing owner. Retain exact proof.
base=subprocess.check_output(['git','show','0f9abe1:src/world/lighthouse_system.gd'],cwd=R).decode().replace('\r\n','\n');live=(R/'src/world/lighthouse_system.gd').read_text()
(P/'static-baseline-failure.json').write_text(json.dumps(dict(file='src/world/lighthouse_system.gd',baseline_lines=len(base.splitlines()),current_lines=len(live.splitlines()),normalized_bytes_equal=base==live,threshold=520,action='No unrelated refactor or threshold change. Existing validator failure retained.'),indent=2))
print('Preserved',sum(x['checked_files'] for x in out.values()),'original file records across',len(out),'worktrees; installed hash unchanged',sha)
