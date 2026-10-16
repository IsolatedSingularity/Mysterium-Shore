"""Read-only preservation audit and docs-only authority transport for R4-B."""
import hashlib
import json
import pathlib
import subprocess

TASK = pathlib.Path(__file__).resolve().parents[2]
ROOT = TASK.parent.parent
OUT = TASK / 'docs/reviews/r4-b-atmosphere-20261016'
OUT.mkdir(parents=True, exist_ok=True)
def git(*args, cwd=ROOT):
    return subprocess.check_output(['git', *args], cwd=cwd)
def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

manifest = json.loads((ROOT/'artifacts/releases/windows/build-manifest.json').read_text())
matches, newline_only, mismatches = [], [], []
for group in ['runtime_files', 'configuration_files']:
    for name, expected in manifest[group].items():
        path = TASK/name
        original = pathlib.Path(manifest['source_root'])/name
        if not path.exists():
            mismatches.append([name, 'missing'])
        elif sha(path) == expected:
            matches.append(name)
        elif path.read_bytes().replace(b'\r\n', b'\n') == original.read_bytes().replace(b'\r\n', b'\n'):
            newline_only.append(name)
        else:
            mismatches.append([name, sha(path), expected])

worktrees = []
for record in git('worktree','list','--porcelain').decode().split('\n\n'):
    if not record.strip(): continue
    path = pathlib.Path(record.splitlines()[0][9:])
    status = subprocess.run(['git','-C',str(path),'status','--porcelain=v1'],capture_output=True,text=True)
    worktrees.append({'record':record,'status':status.stdout,'error':status.stderr,'exit_code':status.returncode})
report = {'baseline':'62b8e08a73742c7e4c6c0ff1046d95c30bea3875',
          'canonical':git('rev-parse','origin/agent/roadmap-baseline').decode().strip(),
          'documentation':git('rev-parse','origin/browser/r3-old-b-integrated-trial-20261015').decode().strip(),
          'installed_manifest':manifest,
          'root_head':git('rev-parse','HEAD').decode().strip(),
          'root_status':git('status','--porcelain=v1').decode(),
          'worktrees':worktrees, 'byte_identical':matches,
          'newline_only':newline_only,'mismatches':mismatches,
          'installed_hashes':{n:sha(ROOT/n) for n in ['Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','artifacts/releases/windows/MysteriumShore.exe','artifacts/releases/windows/build-manifest.json','artifacts/releases/windows/active-preview.json']}}
(OUT/'startup-audit.json').write_text(json.dumps(report,indent=2)+'\n')
docs = ['docs/R4_B_AUTHORIZED_SCOPED_ATMOSPHERE_2026_10_16.md',
        'docs/R4_A_REJECTED_REPAIR_STORAGE_REVIEW_2026_10_16.md',
        'docs/R4_A_POST_INSTALL_PERFORMANCE_REPAIR_2026_10_15.md',
        'docs/research/README.md',
        'docs/research/r4-r6-20261015/R4_ATMOSPHERE.md',
        'docs/research/r4-r6-20261015/R4B_R5_R6_BROWSER_CONSULTATION_20261015.md',
        'docs/research/deep-roadmap-20261015/FOREST_COAST_SITE.md',
        'docs/research/deep-roadmap-20261015/ASSETS_EVIDENCE.md',
        'docs/research/deep-roadmap-20261015/R7_RENDERING_PHYSICS.md']
for name in docs:
    path=TASK/name
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(git('show',report['documentation']+':'+name))
# Preserve the current Browser gate separately; do not overwrite divergent runtime maps.
for name in ['docs/ROADMAP.md','docs/roadmap_status.json','docs/CONTRACTS.md','docs/VISUAL_WORKFLOW.md']:
    path=OUT/'authority'/pathlib.Path(name).name
    path.parent.mkdir(parents=True,exist_ok=True)
    path.write_bytes(git('show',report['documentation']+':'+name))
print(json.dumps({'identical':len(matches),'newline_only':len(newline_only),'mismatches':mismatches,'worktrees':len(worktrees)},indent=2))
