"""Repair submillimetre remesh degeneracy before admitting the HRA comparison."""
import bpy,bmesh,json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
path=ROOT/'art_source/r5a-correction/brain-hra-preview.blend'
bpy.ops.wm.open_mainfile(filepath=str(path),load_ui=False,use_scripts=False)
brain=next(o for o in bpy.context.scene.objects if o.type=='MESH')
bm=bmesh.new();bm.from_mesh(brain.data)
bad=[e for e in bm.edges if not e.is_manifold]
print('PRE_REPAIR',len(bad),'max_edge',max((e.calc_length() for e in bad),default=0))
# Only short numerical seams are eligible. Never fill an anatomical cleft.
assert all(e.calc_length()<.025 for e in bad)
bmesh.ops.remove_doubles(bm,verts=[v for v in bm.verts if any(not e.is_manifold for e in v.link_edges)],dist=.001)
bmesh.ops.dissolve_degenerate(bm,dist=.0001,edges=list(bm.edges))
bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=8)
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
bm.to_mesh(brain.data);bm.free();brain.data.validate()
for attempt in range(3):
 bm=bmesh.new();bm.from_mesh(brain.data)
 edges=[e for e in bm.edges if e.is_boundary]
 if not edges:bm.free();break
 assert all(e.calc_length()<.025 for e in edges)
 bmesh.ops.holes_fill(bm,edges=edges,sides=8)
 bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>3])
 bm.to_mesh(brain.data);bm.free();brain.data.validate()
bm=bmesh.new();bm.from_mesh(brain.data)
result={'vertices':len(bm.verts),'faces':len(bm.faces),'boundary_edges':sum(e.is_boundary for e in bm.edges),'nonmanifold_edges':sum(not e.is_manifold for e in bm.edges)}
bm.free()
print('POST_REPAIR',result)
(ROOT/'artifacts/r5a-correction/brain-repair.json').write_text(json.dumps(result,indent=2))
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'art_source/r5a-correction/brain-final.blend'))
bpy.ops.export_scene.gltf(filepath=str(ROOT/'assets/models/organs/brain.glb'),export_format='GLB',export_apply=False,export_yup=True,export_morph=True)
