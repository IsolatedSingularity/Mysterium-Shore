import bpy,bmesh,json
from pathlib import Path
R=Path(__file__).resolve().parents[1]
result={}
for name,file in [('eye','eye.blend'),('brain','brain-final.blend')]:
 bpy.ops.wm.open_mainfile(filepath=str(R/'art_source/r5a-correction'/file),load_ui=False,use_scripts=False)
 rows=[]
 for o in bpy.context.scene.objects:
  if o.type!='MESH':continue
  bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table();bm.edges.ensure_lookup_table()
  bad=[e for e in bm.edges if not e.is_manifold]
  rows.append({'name':o.name,'matrix':[list(v) for v in o.matrix_world],'vertices':len(bm.verts),'faces':len(bm.faces),'bounds':[[min(v.co[i] for v in bm.verts),max(v.co[i] for v in bm.verts)] for i in range(3)],'bad':[{'index':e.index,'length':e.calc_length(),'verts':[v.index for v in e.verts],'faces':len(e.link_faces),'positions':[list(v.co) for v in e.verts]} for e in bad]})
  bm.free()
 result[name]=rows
(R/'artifacts/r5a-final/source-inspect.json').write_text(json.dumps(result,indent=2))
print(json.dumps(result))
