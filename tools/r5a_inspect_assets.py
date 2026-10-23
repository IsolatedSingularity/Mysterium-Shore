import bpy,bmesh,json,struct
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(ROOT/'art_source/r5a-anatomy/eye-proof.blend'),load_ui=False,use_scripts=False)
for o in bpy.context.scene.objects:
 if o.type!='MESH':continue
 bm=bmesh.new();bm.from_mesh(o.data)
 print('EYE',o.name,'transform',o.matrix_world,'bounds',[(min(v.co[i] for v in bm.verts),max(v.co[i] for v in bm.verts)) for i in range(3)],'boundary', [list(v.co) for v in bm.verts if v.is_boundary][:5]);bm.free()
p=ROOT/'artifacts/r5a-correction/hra-brain-female-v1.3.glb'
b=p.read_bytes();n=struct.unpack_from('<I',b,12)[0];g=json.loads(b[20:20+n])
print('HRA ASSET',g['asset'],'external_buffers',g.get('buffers'),'images',g.get('images'))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(p))
rows=[]
for o in bpy.context.scene.objects:
 if o.type=='MESH':rows.append({'name':o.name,'vertices':len(o.data.vertices),'faces':len(o.data.polygons),'bounds_world':[[min((o.matrix_world@v.co)[i] for v in o.data.vertices) for i in range(3)],[max((o.matrix_world@v.co)[i] for v in o.data.vertices) for i in range(3)]]})
(ROOT/'artifacts/r5a-correction/hra-mesh-inventory.json').write_text(json.dumps(rows,indent=2))
print('HRA OBJECTS',len(rows));print(sorted(rows,key=lambda r:r['vertices'],reverse=True)[:10])
