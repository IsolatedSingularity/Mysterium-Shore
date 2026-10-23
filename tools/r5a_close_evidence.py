"""Close local evidence without changing any original owner's files."""
from pathlib import Path
import json,hashlib,shutil,subprocess
ROOT=Path(__file__).resolve().parents[1]
ART=ROOT/'artifacts/r5a-correction'
PACK=ROOT/'docs/reviews/r5a-artistic-correction-20261023'
checks=PACK/'checks';checks.mkdir(exist_ok=True)
records=json.loads((ART/'preservation.json').read_text())
changed=[];verified=0;unavailable=[]
for r in records:
 if 'unavailable' in r:unavailable.append(r);continue
 p=Path(r['path'])
 if not p.is_file() or hashlib.sha256(p.read_bytes()).hexdigest()!=r['sha256']:changed.append(r['path'])
 else:verified+=1
(checks/'owner-preservation.json').write_text(json.dumps({'verified_unchanged':verified,'changed_or_missing':changed,'unavailable_worktrees':unavailable},indent=2))
assert not changed,changed
for f in ['final-production-import.txt','neutral-complete-console.txt','walk.log','stairs.log','pickup-reset-final.log','motion-final.log','static-validation.txt','export-audit.json','brain-repair.json','baseline-route-normal.txt','performance.log']:
 shutil.copy2(ART/f,checks/f)
negative=checks/'negative';negative.mkdir(exist_ok=True)
for f in ['brain-repair.log','baseline-route.txt','comparisons-console.txt','motion-console.txt','pickup-reset.log','export-audit-console.txt']:
 shutil.copy2(ART/f,negative/f)
# Preserve measured values; correct a misleading legacy p95-only field label.
p=ART/'performance.json';data=json.loads(p.read_text())
for v in data.values():
 if isinstance(v,dict) and 'max_ms' in v:
  if 'minimum60' in v:v['p95_60']=v.pop('minimum60')
  if 'stretch144' in v:v['p95_stretch144']=v.pop('stretch144')
  v['all_frames_60']=v['max_ms']<=1000/60
data['method']='480x270; uncapped; normal existing cache; first encounter after standard startup, NOT cache-disabled cold GPU; no screenshots/readback in timing windows; p95 and strict all-frame 60 fps separate; 144 fps is p95 stretch only'
data['reporting_note']='Measured numbers unchanged. Original log retained. Field labels corrected after audit; no rerun or acceptance relaxation.'
p.write_text(json.dumps(data,indent=2))
preview=ROOT/'assets/models/organs/brain-hra-preview.glb'
if preview.exists():shutil.move(str(preview),str(ROOT/'art_source/r5a-correction/brain-hra-preview.glb'))
metadata=preview.with_suffix('.glb.import')
if metadata.exists():shutil.move(str(metadata),str(ART/'intermediate-brain-import.txt'))
uids=[]
for folder in ['src','shaders','scenes','tests']:
 for p in (ROOT/folder).rglob('*.uid'):
  uids.append({'path':p.relative_to(ROOT).as_posix(),'uid':p.read_text().strip()})
(checks/'uid-inventory.json').write_text(json.dumps(uids,indent=2))
files=['project.godot','src/world/living_organ.gd','src/world/ocean_system.gd','src/world/hill_route.gd','shaders/environment/living_organ.gdshader','assets/models/organs/eye.glb','assets/models/organs/brain.glb','assets/models/organs/eye-albedo.png']
(checks/'runtime-source-hashes.json').write_text(json.dumps({f:hashlib.sha256((ROOT/f).read_bytes()).hexdigest() for f in files},indent=2))
videos={}
for clip in ['amber','green','walk']:
 videos[clip]=json.loads(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration:stream=width,height,codec_type,nb_frames','-of','json',str(PACK/'evidence'/f'{clip}.mp4')]))
(checks/'video-streams.json').write_text(json.dumps(videos,indent=2))
print('PRESERVATION',verified,'unchanged;',len(unavailable),'unavailable worktrees recorded; evidence closure complete')
