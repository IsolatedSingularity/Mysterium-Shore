import bpy
from pathlib import Path
R=Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(R/'art_source/r5a-final/brain.blend'),load_ui=False,use_scripts=False)
o=next(o for o in bpy.context.scene.objects if o.type=='MESH')
print('ATTRIBUTES',[(a.name,a.domain,a.data_type) for a in o.data.attributes])
print('NORMALS',o.data.has_custom_normals,'SHARP',sum(e.use_edge_sharp for e in o.data.edges),'SMOOTH',sum(f.use_smooth for f in o.data.polygons),'TRANSFORM',o.matrix_world)
