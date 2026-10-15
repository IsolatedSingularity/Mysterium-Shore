"""Package immutable prior evidence and derive review tables. Does not run Godot."""
import csv,json,math,pathlib,shutil,hashlib
from audit import COLLECTOR,HERE,digest,save
E=HERE/'evidence'; E.mkdir(exist_ok=True)
folders={'siting':'collector-siting-20261014','reveal':'collector-reveal-20261014','gallery':'collector-gallery-20261014'}
selected={
 'siting':['README.md','git-final.json','reproduction.md','approach-comparison.png','fixed-comparison.png','siting-comparison.png','walking-comparison.mp4','mesh-evidence.zip','oriented/comparison.json','oriented/clearance.json','oriented/geometry.json','preflight/comparison.json','preflight/clearance.json','fixed-before/manifest.json','fixed-preview/manifest.json','motion-before/manifest.json','motion-preview/manifest.json','verification.json','r3.json','water.json'],
 'reveal':['README.md','git-final.json','occlusion-diagnostics.png','protected-section.png','section-and-mask.json'],
 'gallery':['README.md','git-final.json','design.md','model-inspection-NOT-GAMEPLAY.png']}
copied=[]
for label,names in selected.items():
    for name in names:
        src=COLLECTOR/'docs/reviews'/folders[label]/name
        dst=E/label/name;dst.parent.mkdir(parents=True,exist_ok=True)
        shutil.copyfile(src,dst)
        assert digest(src)==digest(dst)
        copied.append({'source':src.relative_to(COLLECTOR).as_posix(),'copy':dst.relative_to(HERE).as_posix(),'sha256':digest(src)})
owners=['src/world/collector_gallery.gd','src/world/industrial_chasm.gd','src/world/descent_route.gd','src/world/abyss_system.gd','tests/integration/collector_gallery_siting.gd','tests/integration/collector_gallery_siting_oriented.gd','tests/integration/collector_gallery_siting_walk.gd','tests/integration/collector_gallery_sightlines.gd','tests/integration/collector_gallery_protection.gd','tools/qa/collector_siting_clearance.py','art_source/collector_gallery/PROVENANCE.json']
for name in owners:
    src=COLLECTOR/name;dst=E/'source'/name
    dst=dst.with_suffix(dst.suffix+'.txt');dst.parent.mkdir(parents=True,exist_ok=True);shutil.copyfile(src,dst)
    copied.append({'source':name,'copy':dst.relative_to(HERE).as_posix(),'sha256':digest(src)})
save('copied-evidence.json',copied)
oriented=json.loads((E/'siting/oriented/comparison.json').read_text())
rows=[]
for v in oriented['sites'][0]['views']:
    for r in v['rays']:
        h=r['hits'][0] if r['hits'] else {}
        rows.append({'t':v['t'],'target':r['target'],'u':r['screen'][0],'v':r['screen'][1],'in_frustum':r['in_frustum'],'first_owner':h.get('owner','NONE'),'distance':h.get('distance',''),'world':r['world'],'first_at':h.get('at',[])})
save('landmark-rays.json',rows)
with (HERE/'landmark-rays.csv').open('w',newline='') as f:
    w=csv.DictWriter(f,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
fixed=json.loads((E/'siting/fixed-preview/manifest.json').read_text())
pre=json.loads((E/'siting/preflight/comparison.json').read_text())
cameras={'note':'Historical exact transforms; retain as diagnostic/regression views. Not a new renderer run. World metres, basis columns X Y Z; Godot looks along -Z. Near 0.16, far 240000, vertical FOV 69, 480x270.', 'fixed':fixed['frames'], 'sites':[{k:s[k] for k in ['id','origin','yaw','views']} for s in pre['sites']], 'walking':{'source':'evidence/siting/motion-preview/manifest.json','protocol':'evidence/source/tests/integration/collector_gallery_siting_walk.gd.txt','saved_frames':188,'fps':15,'duration_s':188/15,'backward_capture_exists':False}}
save('cameras.json',cameras)
print('Copied',len(copied),'files')
for v in oriented['sites'][0]['views']:
    subset=[r for r in rows if r['t']==v['t']]
    print('t=',v['t'],'pitch=',v['pitch_degrees'],'yaw delta=',v['glance_yaw_degrees'])
    print([(r['target'],r['first_owner'],round(r['distance'],2) if r['distance']!='' else None) for r in subset])
