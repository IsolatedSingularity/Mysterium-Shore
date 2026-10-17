"""Neutral source inspection in the already-installed Blender, no game edits."""
import bpy, json, math, sys
from pathlib import Path
from mathutils import Vector
OUT=Path(__file__).resolve().parents[2]/'artifacts/r5a/source-research'
cases={
 'brain':OUT/'ccf-3d-reference-object-library/VH_Female/v1.0/Allen_F_Brain_v1.0.glb',
 'eye':OUT/'makehuman/makehuman/data/eyes/high-poly/high-poly.obj',
 'body':OUT/'makehuman/makehuman/data/3dobjs/base.obj'}
if '--hra-eye' in sys.argv:
 cases={'hra-eye':OUT/'ccf-3d-reference-object-library/VH_Female/v1.4/3d-vh-f-eye-l.glb'}
report={}
for label,path in cases.items():
 bpy.ops.wm.read_factory_settings(use_empty=True)
 if path.suffix=='.glb': bpy.ops.import_scene.gltf(filepath=str(path))
 else: bpy.ops.wm.obj_import(filepath=str(path))
 meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
 info=[]
 for o in meshes:
  o.data.calc_loop_triangles()
  info.append({'name':o.name,'vertices':len(o.data.vertices),'triangles':len(o.data.loop_triangles),'uv_layers':len(o.data.uv_layers),'materials':[m.name if m else None for m in o.data.materials],'shape_keys':list(o.data.shape_keys.key_blocks.keys()) if o.data.shape_keys else [],'dimensions':list(o.dimensions),'modifiers':[m.type for m in o.modifiers]})
 pts=[o.matrix_world@Vector(c) for o in meshes for c in o.bound_box]
 low=Vector([min(p[i] for p in pts) for i in range(3)]); high=Vector([max(p[i] for p in pts) for i in range(3)])
 center=(low+high)*.5; span=max(high-low)
 report[label]={'file':str(path),'bounds_min':list(low),'bounds_max':list(high),'meshes':info,'textures':[im.name for im in bpy.data.images]}
 scene=bpy.context.scene;scene.render.engine='BLENDER_WORKBENCH'
 scene.display.shading.light='STUDIO';scene.display.shading.studiolight_rotate_z=.4
 scene.display.shading.color_type='SINGLE';scene.display.shading.single_color=(.56,.53,.49)
 scene.display.shading.show_shadows=True;scene.display.shading.show_cavity=True
 scene.display.shading.cavity_type='BOTH';scene.display.shading.background_type='WORLD'
 scene.world=bpy.data.worlds.new('Neutral');scene.world.color=(.14,.14,.14)
 scene.render.resolution_x=720;scene.render.resolution_y=720;scene.render.resolution_percentage=100
 for view,direction in [('front',Vector((0,-1,.25))),('side',Vector((1,0,.25)))]:
  data=bpy.data.cameras.new(view);cam=bpy.data.objects.new(view,data);scene.collection.objects.link(cam)
  cam.location=center+direction.normalized()*span*2.3
  cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler();data.type='ORTHO';data.ortho_scale=span*1.15
  data.clip_start=span*.01;data.clip_end=span*10
  suffix='-clip-corrected' if '--hra-eye' in sys.argv else ''
  scene.camera=cam;scene.render.filepath=str(OUT/(label+'-'+view+suffix+'.png'));bpy.ops.render.render(write_still=True)
(OUT/('mesh-inspection-hra-eye.json' if '--hra-eye' in sys.argv else 'mesh-inspection.json')).write_text(json.dumps(report,indent=2))
