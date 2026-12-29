"""Inspect actual GLB bytes, including topology after UV seam welding and morph bounds."""
import struct,json,math,collections,hashlib,subprocess
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
reports=[]
for name in ['eye','brain']:
 path=ROOT/'assets/models/organs'/f'{name}.glb';data=path.read_bytes()
 size=struct.unpack_from('<I',data,12)[0];g=json.loads(data[20:20+size]);binary=data[28+size:]
 def accessor(index):
  a=g['accessors'][index]
  count={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4}[a['type']]
  fmt={5126:'f',5125:'I',5123:'H',5121:'B'}[a['componentType']]
  values=[(0,)*count for _ in range(a['count'])]
  if 'bufferView' in a:
   v=g['bufferViews'][a['bufferView']]
   offset=v.get('byteOffset',0)+a.get('byteOffset',0);step=v.get('byteStride',struct.calcsize(fmt)*count)
   values=[struct.unpack_from('<'+fmt*count,binary,offset+i*step) for i in range(a['count'])]
  if 'sparse' in a:
   sparse=a['sparse'];iv=sparse['indices'];vv=sparse['values']
   itype={5125:'I',5123:'H',5121:'B'}[iv['componentType']]
   io=g['bufferViews'][iv['bufferView']].get('byteOffset',0)+iv.get('byteOffset',0)
   vo=g['bufferViews'][vv['bufferView']].get('byteOffset',0)+vv.get('byteOffset',0)
   for i in range(sparse['count']):
    target=struct.unpack_from('<'+itype,binary,io+i*struct.calcsize(itype))[0]
    values[target]=struct.unpack_from('<'+fmt*count,binary,vo+i*struct.calcsize(fmt)*count)
  return values
 record={'asset':name,'sha256':hashlib.sha256(data).hexdigest(),'external_buffers':any('uri' in b for b in g['buffers']),'meshes':[]}
 for mesh in g['meshes']:
  edge_counts=collections.Counter();points={};normals=[];displacements=[];floor_motion=[];triangles=0;degenerate=0;attribute_checks=[]
  for primitive in mesh['primitives']:
   positions=accessor(primitive['attributes']['POSITION']);normals+=accessor(primitive['attributes']['NORMAL'])
   attrs=primitive['attributes'];rest_error=None
   finite=all(all(math.isfinite(c) for c in row) for a in attrs.values() for row in accessor(a))
   if 'TEXCOORD_1' in attrs and 'COLOR_0' in attrs:
    uv2=accessor(attrs['TEXCOORD_1']);color=accessor(attrs['COLOR_0']);ca=g['accessors'][attrs['COLOR_0']]
    scale=65535 if ca.get('normalized') and ca['componentType']==5123 else (255 if ca.get('normalized') and ca['componentType']==5121 else 1)
    rest_error=max(max(abs(p[0]-uv[0]),abs(p[1]-(co[2]/scale-.5)*4),abs(p[2]-(1-uv[1]))) for p,uv,co in zip(positions,uv2,color))
   attribute_checks.append({'finite':finite,'uv': 'TEXCOORD_0' in attrs,'rest_uv2': 'TEXCOORD_1' in attrs,'rest_coordinate_max_error_m':rest_error,'material':primitive.get('material')})
   ids=[]
   for p in positions:
    key=tuple(round(c,6) for c in p)
    if key not in points:points[key]=len(points)
    ids.append(points[key])
   indices=[r[0] for r in accessor(primitive['indices'])]
   for i in range(0,len(indices),3):
    tri=[ids[x] for x in indices[i:i+3]]
    if len(set(tri))<3:degenerate+=1;continue
    triangles+=1
    for a,b in zip(tri,tri[1:]+tri[:1]):edge_counts[tuple(sorted((a,b)))]+=1
   low=min(p[1] for p in positions)
   for target in primitive.get('targets',[]):
    deltas=accessor(target['POSITION'])
    displacements.append(max(math.sqrt(sum(c*c for c in p)) for p in deltas))
    floor_motion.append(max((abs(d[1]) for p,d in zip(positions,deltas) if p[1]<low+.1),default=0))
  record['meshes'].append({'name':mesh.get('name'),'triangles':triangles,'degenerate_triangles':degenerate,'attributes':attribute_checks,'welded_vertices':len(points),'boundary_edges':sum(v==1 for v in edge_counts.values()),'nonmanifold_edges':sum(v!=2 for v in edge_counts.values()),'finite_unit_normals':all(all(math.isfinite(c) for c in p) and .98<sum(c*c for c in p)<1.02 for p in normals),'morph_max_displacement':displacements,'bottom_morph_y_displacement':floor_motion})
 reports.append(record)
uids=collections.defaultdict(list)
for folder in ['src','shaders','scenes','tests']:
 for p in (ROOT/folder).rglob('*.uid'):uids[p.read_text().strip()].append(str(p.relative_to(ROOT)))
result={'exports':reports,'duplicate_uid_sidecars':{k:v for k,v in uids.items() if len(v)>1},'baseline_main_lines':len(subprocess.check_output(['git','show','50fc0e8d:src/core/main.gd'],cwd=ROOT).splitlines())}
(ROOT/'artifacts/r5a-final/export-audit.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result,indent=2))
