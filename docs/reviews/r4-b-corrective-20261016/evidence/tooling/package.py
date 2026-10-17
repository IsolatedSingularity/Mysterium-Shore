from pathlib import Path
import json,gzip,hashlib,shutil,subprocess
O=Path(__file__).parent;W=O.parents[2];P=W/'docs/reviews/r4-b-corrective-20261016';E=P/'evidence';M=P/'media'
E.mkdir(exist_ok=True);M.mkdir(exist_ok=True)
(P/'.gitattributes').write_text('* -text\n')
def copy(src,dst):
    dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst)
for name in ['before.json','baseline-identity.json','historical-spikes.json','timing-summary.json','checks.json','protection.json','particle-reuse-only.gd','targeted-route-tested.gd','installed-verifier.txt','remote-before.txt','remote-after.txt']:
    if (O/name).exists():copy(O/name,E/name)
for d in O.iterdir():
    if not d.is_dir() or d.name in ['recovery','production-media']:continue
    for name in ['command.json','stdout.txt','state.json','cancellation.json','safety.json','result.json','diagnostic-override.cfg']:
        if (d/name).exists():copy(d/name,E/d.name/name)
    for name in ['profile.json','route/result.json']:
        p=d/name
        if p.exists():
            dest=E/d.name/(name.replace('/','-')+'.gz');dest.parent.mkdir(parents=True,exist_ok=True)
            dest.write_bytes(gzip.compress(p.read_bytes(),mtime=0))
for src in O.glob('*.py'):copy(src,E/'tooling'/src.name)
if (O/'production-media').exists():
    for src in (O/'production-media').iterdir():
        if src.suffix in ['.mp4','.flac','.png','.json','.txt','.cfg']:copy(src,M/src.name)
sources=['src/systems/atmosphere_warmup.gd','tests/integration/r4b_startup_state.gd','tests/integration/r4b_targeted_route.gd','tests/integration/r4b_continuous_route.gd','tests/integration/r4b_startup_observer.gd','src/core/main.gd','project.godot']
identity={'commit':subprocess.check_output(['git','rev-parse','HEAD'],cwd=W,text=True).strip(),'source_hashes':{n:hashlib.sha256((W/n).read_bytes()).hexdigest() for n in sources},'main':'941703f7bee4075e1a87e4822162bc35ccc9bccb','initial_candidate':'48ff51d7dd71d06ad2c50d356d54244b72c7eee9','exported':False,'installed':False}
(P/'source-identity.json').write_text(json.dumps(identity,indent=2)+'\n')
hashes={str(p.relative_to(P)).replace('\\','/'):hashlib.sha256(p.read_bytes()).hexdigest() for p in P.rglob('*') if p.is_file() and p.name!='SHA256SUMS.json'}
(P/'SHA256SUMS.json').write_text(json.dumps(hashes,indent=2)+'\n');print('packaged',len(hashes),'files')
