import json,pathlib,struct,hashlib,math
R=pathlib.Path.cwd();S=R/'art_source/old_b_integrated';P=R/'docs/reviews/old-b-integrated-20261015';q=R/'artifacts/qa/old-b-integrated'
raw=(R/'assets/models/old_b_integrated/old_b_integrated.glb').read_bytes();length,kind=struct.unpack_from('<II',raw,12);g=json.loads(raw[20:20+length]);attrs=[p['attributes'] for m in g['meshes'] for p in m['primitives']]
report=dict(glb_sha256=hashlib.sha256(raw).hexdigest(),glb_bytes=len(raw),mesh_count=len(g['meshes']),primitives=len(attrs),all_normals=all('NORMAL' in a for a in attrs),all_uv=all('TEXCOORD_0' in a for a in attrs),all_tangents=all('TANGENT' in a for a in attrs),material_names=[m.get('name') for m in g['materials']],meters_per_repeat=dict(concrete=2.16,steel=2),selected_kit='Modular Industrial Pipes 01; pipe08 native-scale valve, source UVs retained',rights='CC0; source and six maps retained with provider MD5 and SHA256. Original source geometry, no source scripts executed.')
(P/'asset-inspection.json').write_text(json.dumps(report,indent=2))
# Actual recorded camera and physics identities, without imposing stronger clock claims.
a=json.load(open(q/'old-B-480/manifest.json'));b=json.load(open(q/'candidate-480-final/manifest.json'))
keys=['eye','origin','fov','near','far','position','physics_tick'];diff=[]
for x,y in zip(a['frames'],b['frames']):
 for k in keys:
  if x[k]!=y[k]:diff.append(dict(view=x['file'],key=k,old=x[k],new=y[k]))
(P/'camera-equivalence.json').write_text(json.dumps(dict(views=len(a['frames']),differences=diff,clock_policy=b['clock_policy'],renderer=b['renderer'],source='Fresh old-B and final candidate; identical inherited shot order at fixed60. Shader TIME has the inherited limitation; no claim of cross-driver pixel determinism.'),indent=2))
# Measured shortest gap from the authored rear ledge's front/top edge to route centers.
atlas=json.load(open(R/'docs/reviews/nihei-composition-20261015/survey.json'));route=atlas['route'];inventory=json.load(open(S/'authored-inventory.json'))
pts=[]
for o in inventory:
 if o['name'].startswith('RearServiceLedge'):
  # Blender bounds to Godot XYZ.
  pts.extend([[v[0],v[2],-v[1]] for v in o['bounds_world']])
best=min((math.dist(p,r),p,r,i) for p in pts for i,r in enumerate(route))
(P/'access-gap.json').write_text(json.dumps(dict(status='HOLD',method='Nearest authored ledge bounding corner to retained route center samples, not a walkable-clearance proof. Source inspection confirms no authored link from retained stair to rear ledge.',minimum_corner_to_route_center_m=best[0],ledge_corner=best[1],route_point=best[2],route_index=best[3],source_inspection='Internal inspection deck, ladder and rear ledge connect to one another. No personnel connection from protected stairs exists. No protected rail was removed.'),indent=2))
print(json.dumps(report,indent=2));print('camera mismatches',len(diff),'access corner distance',best[0])
