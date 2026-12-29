import bpy
import json
from pathlib import Path
root = Path(__file__).resolve().parents[1]
bpy.ops.wm.open_mainfile(filepath=str(root / 'art_source/r5a-anatomy/drummyfish/head.blend'), load_ui=False, use_scripts=False)
print('CC0_CONTENTS', json.dumps([{'name':o.name,'type':o.type,'vertices':len(o.data.vertices) if o.type=='MESH' else 0,'bounds':[list(v) for v in o.bound_box] if o.type=='MESH' else []} for o in bpy.data.objects]))
