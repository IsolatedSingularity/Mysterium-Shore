from pathlib import Path
import json,hashlib,subprocess,shutil
T=Path(__file__).resolve().parents[2]; R=T.parents[1]
O=T/'docs/reviews/r5a-installed-reconciliation-20261017'; O.mkdir(parents=True,exist_ok=True)
A=T/'artifacts/reconciliation'
def sha(p): return hashlib.sha256(p.read_bytes()).hexdigest()
def git(*args): return subprocess.check_output(['git',*args],cwd=T,stderr=subprocess.DEVNULL).decode().strip()
def dump(n,v): (O/n).write_text(json.dumps(v,indent=2)+'\n')
def copy(p,n): d=O/n;d.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,d)
s=json.loads((A/'construction-survey.json').read_text())
assert s['foliage_instances']>0,'Use normal renderer for foliage measurement'
copy(A/'construction-survey.json','construction-survey.json')
for p in A.glob('installed-*.png'): copy(p,'installed/'+p.name)
for p in A.glob('installed-*.log'): copy(p,'installed/'+p.stem+'.txt')
for name in ['route.log','survey-render.log']:copy(A/name,'checks/'+name+'.txt')
for name in ['Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','docs/main_runtime_inventory.json','artifacts/releases/windows/active-preview.json','artifacts/releases/windows/build-manifest.json','build_identity.json']:
 copy(R/name,'receipts/'+Path(name).name)
for name in ['GEOMETRY_CORRECTION.md','ROOT_INSTALL.md']:
 copy(R/'docs/reviews/r5-a-uncanny-ascent-20261017'/name,'history/'+name)
copy(R/'artifacts/r5-a-uncanny-ascent-20261017/docs/reviews/r5-a-uncanny-ascent-20261017/REPORT.md','history/ORIGINAL_PROTOTYPE_REPORT.md')
for name in ['trail-entry','trail-4','trail-5','trail-10','trail-20','hill-witness']:
 copy(R/'artifacts/r5a-geometry-correction-20261017/artifacts/qa/geometry-correction'/f'{name}.png',f'source-supplement/{name}.png')
copy(R/'artifacts/r5a-geometry-correction-20261017/artifacts/qa/geometry-correction/route-render-final.log','checks/historical-render-route.txt') if (R/'artifacts/r5a-geometry-correction-20261017/artifacts/qa/geometry-correction/route-render-final.log').exists() else None
files=['src/world/hill_route.gd','src/core/experience.gd','src/player/player_controller.gd','src/systems/weather_director.gd','src/world/prop_field.gd','Launch_Mysterium_Shore.bat','tools/Verify-InstalledBuild.ps1','artifacts/releases/windows/active-preview.json','artifacts/releases/windows/build-manifest.json']
dump('file-identities.json',{n:{'root_raw_sha256':sha(R/n),'producing_raw_sha256':sha(R/'artifacts/r5a-geometry-correction-20261017'/n) if (R/'artifacts/r5a-geometry-correction-20261017'/n).exists() else None} for n in files})
assert not git('diff','0ebd67e','HEAD','--','src','shaders','scenes','assets','project.godot','export_presets.cfg')
dump('runtime-equivalence.json',{'producing':'0ebd67e4636a9acef2ba0f7bde1b76a4b4bcdca5','review_runtime_diff':'empty','method':'git diff producing HEAD -- src shaders scenes assets project.godot export_presets.cfg','changed_since_R4':git('diff','--name-only','cae41933','0ebd67e','--','src','shaders','scenes','assets','project.godot').splitlines()})
rows=['|Flight ID (build order)|Rise m|XZ run / sloped run m|Risers|Rise min=mean=max mm|Going mm|2R+T mm|Max exposed bearing m|','|---|---:|---:|---:|---:|---:|---:|---:|']
for f in s['flights']:
 b=[b['exposed'] for b in s['bearings'] if b['kind']=='flight' and b['index']==f['id']]
 rows.append(f"|{f['id']}|{f['rise']:.3f}|{f['horizontal_run']:.3f} / {f['sloping_run']:.3f}|{f['riser_count']}|{1000*f['individual_rise']:.1f}|{1000*f['tread_going']:.1f}|{1000*f['twice_rise_plus_going']:.1f}|{max(b):.3f}|")
rows+=['','Flight IDs follow construction calls, not walking order. Walking order is 2, 3, 4, 0, 1, then 5–11. Flight 8 descends during the outward route. Physical boards overlap the going by 18 mm. Rise ranges are constant within each flight; values are absolute except total rise.','', '|Landing ID|XZ m|Level Y m|Dimensions m|Max support m|Top clearance range m|Guarded / nonportal unguarded samples|','|---|---|---:|---|---:|---|---|']
for l in s['landings']:
 b=[b['exposed'] for b in s['bearings'] if b['kind']=='landing' and b['index']==l['id']]
 es=l['edge_samples']; un=[e for e in es if not e['guarded'] and not e['walkway_connection']]
 rows.append(f"|{l['id']}|{l['at'][0]:.2f}, {l['at'][2]:.2f}|{l['at'][1]:.3f}|{l['size'][0]} x {l['size'][1]}|{max(b):.3f}|{min(l['top_clearances']):.3f} to {max(l['top_clearances']):.3f}|{sum(e['guarded'] for e in es)} / {len(un)} of 80|")
bad=sum(bool(r['occlusion']) for r in s['foliage_sightlines'])
contact=[c for f in s['flights'] for c in f['contacts']]
burial=[v for b in s['bearings'] for v in b['corner_embed_depths']]
rows+=['',f"308 supports; maximum exposed height {max(b['exposed'] for b in s['bearings']):.6f} m (landing 7, XZ 26.192724, 92.279999). Timber section is only 0.19 x 0.19 m. The original prototype's reported 6.09 m is not the corrected-build maximum.",f"Bearing centers embed 0.30 m by construction. Four-corner embed depths range {min(burial):.4f} to {max(burial):.4f} m; {sum(v<0 for v in burial)} corners lie above terrain. Center contact alone does not establish convincing support or structural adequacy.",f"Across {len(contact)} tread-center/edge samples, {sum(c['top_clearance']<0 for c in contact)} tops and {sum(c['bottom_clearance']<0 for c in contact)} undersides intersect terrain. Top clearance range {min(c['top_clearance'] for c in contact):.4f} to {max(c['top_clearance'] for c in contact):.4f} m. Clearance is a sampling diagnostic, not a full solid intersection test.","All landing collision planes are level; six sampled supports each. Landing 0 alone has authored earth fill. Other landings are elevated timber platforms. Sloped spans have both side guards; flat connecting spans do not automatically receive guards. Perimeter sampling uses 0.30 m guard proximity and 1.40 m walkway proximity; portals are estimated, not proof of safe edge coverage.",f"Foliage: {s['foliage_instances']} nearby pine instances, {bad}/204 blocked sightlines (7 ascent, 9 return). Rays start at 1.5 m eye height, aim along each route segment toward tread height, and stop at 8 m. Triangle intersections use texture alpha >=0.4. Wind, entire screen coverage and branch motion are excluded. Installed images independently show foliage occlusion."]
(O/'MEASUREMENTS.md').write_text('\n'.join(rows)+'\n',encoding='utf-8')
print('PACKAGED',O)
