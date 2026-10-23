import bpy, bmesh, json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.obj_import(filepath=str(ROOT/'art_source/r5a-anatomy/makehuman/makehuman/data/eyes/high-poly/high-poly.obj'),forward_axis='Z',up_axis='Y')
bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.separate(type='LOOSE');bpy.ops.object.mode_set(mode='OBJECT')
result=[]
for o in bpy.context.scene.objects:
 if o.type!='MESH':continue
 bpy.context.view_layer.objects.active=o
 bm=bmesh.new();bm.from_mesh(o.data)
 result.append({'name':o.name,'vertices':len(o.data.vertices),'faces':len(o.data.polygons),'bounds':[[min(v.co[i] for v in o.data.vertices) for i in range(3)],[max(v.co[i] for v in o.data.vertices) for i in range(3)]],'boundary_vertices':[list(v.co) for v in bm.verts if v.is_boundary],'materials':[m.name for m in o.data.materials]})
 bm.free()
(ROOT/'artifacts/r5a-correction/eye-source-topology.json').write_text(json.dumps(result,indent=2))
for r in result:print({k:v if k!='boundary_vertices' else len(v) for k,v in r.items()})
