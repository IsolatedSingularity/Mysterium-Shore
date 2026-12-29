"""Bounded DCC correction of admitted source anatomy. Blender 4.5.14."""
import bpy,bmesh,json,math,shutil
from mathutils import Vector
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/models/organs'
SOURCE=ROOT/'art_source/r5a-correction'
SOURCE.mkdir(parents=True,exist_ok=True);(SOURCE/'.gdignore').touch()
REPORT=[]
def activate(o):
 bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
def finish(o):
 activate(o)
 bm=bmesh.new();bm.from_mesh(o.data)
 if 'Optic' in o.name:bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.00001)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(o.data)
 o.data.validate()
 REPORT.append({'mesh':o.name,'vertices':len(bm.verts),'faces':len(bm.faces),'boundary_edges':sum(e.is_boundary for e in bm.edges),'nonmanifold_edges':sum(not e.is_manifold for e in bm.edges)})
 bm.free()
 for p in o.data.polygons:p.use_smooth=True
def export(name):
 bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE/(name+'.blend')))
 destination=SOURCE if name=='brain-hra-preview' else OUT
 bpy.ops.export_scene.gltf(filepath=str(destination/(name+'.glb')),export_format='GLB',export_apply=False,export_yup=True,export_morph=True)

bpy.ops.wm.open_mainfile(filepath=str(ROOT/'art_source/r5a-anatomy/eye-proof.blend'),load_ui=False,use_scripts=False)
eye=bpy.data.objects['MakeHumanEyeSurface'];activate(eye)
# Extend the source's actual boundary loop. No detached covering sphere.
bm=bmesh.new();bm.from_mesh(eye.data)
ring=sorted([v for v in bm.verts if v.is_boundary],key=lambda v:math.atan2(v.co.z,v.co.x))
start=[v.co.copy() for v in ring];previous=ring
posterior=bpy.data.materials.new('PosteriorSclera');eye.data.materials.append(posterior)
for j in range(1,9):
 angle=(j/9)*math.pi/2
 new=[]
 for p in start:
  new.append(bm.verts.new((p.x*math.cos(angle),p.y+.48*math.sin(angle),p.z*math.cos(angle))))
 for k in range(len(ring)):
  face=bm.faces.new((previous[k],previous[(k+1)%len(ring)],new[(k+1)%len(ring)],new[k]));face.material_index=1
 previous=new
tip=bm.verts.new((0,sum(p.y for p in start)/len(start)+.48,0))
for k in range(len(ring)):
 f=bm.faces.new((previous[k],previous[(k+1)%len(ring)],tip));f.material_index=1
bm.to_mesh(eye.data);bm.free()
# A small continuous dome is opaque: no sorting-dependent transparent glass ball.
for v in eye.data.vertices:
 r=math.hypot(v.co.x,v.co.z)
 if v.co.y<-.20 and r<.29:v.co.y-=.045*(1-(r/.29)**2)**2
activate(eye)
for mod in list(eye.modifiers):bpy.ops.object.modifier_apply(modifier=mod.name)
finish(eye)
# Preserve a continuous closed attachment, seated into the completed posterior.
old=bpy.data.objects.get('OpticNerveAttachment');bpy.data.objects.remove(old,do_unlink=True)
curve=bpy.data.curves.new('OpticAttachment','CURVE');curve.dimensions='3D';curve.resolution_u=12
curve.bevel_depth=.075;curve.bevel_resolution=3;curve.use_fill_caps=True
s=curve.splines.new('BEZIER');s.bezier_points.add(5)
for p,co,r in zip(s.bezier_points,[(.035,.72,-.04),(.07,.90,-.08),(.08,1.04,-.22),(.03,1.08,-.37),(-.12,1.02,-.49),(-.24,.92,-.53)],[1.65,1.22,1.0,.85,.72,.65]):
 p.co=co;p.radius=r;p.handle_left_type=p.handle_right_type='AUTO'
nerve=bpy.data.objects.new('OpticNerveAttachment',curve);bpy.context.collection.objects.link(nerve)
nerve.data.materials.append(bpy.data.materials.new('OpticTissue'));activate(nerve);bpy.ops.object.convert(target='MESH');finish(nerve)
# Localized tension shapes; attachment endpoint stays planted and globe stays rigid.
nerve.shape_key_add(name='Basis');key=nerve.shape_key_add(name='Tension')
for i,v in enumerate(nerve.data.vertices):
 weight=math.exp(-((v.co.y-.94)/.15)**2)*max(0,min(1,(v.co.z+.49)/.25))
 key.data[i].co+=Vector((.016*weight,0,.010*weight))
export('eye')

bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(SOURCE/'nih-3DPX-020959-v2-original.glb'))
objects=[o for o in bpy.context.scene.objects if o.type=='MESH']
points=[o.matrix_world@v.co for o in objects for v in o.data.vertices]
lo=Vector([min(p[i] for p in points) for i in range(3)]);hi=Vector([max(p[i] for p in points) for i in range(3)])
center=(lo+hi)/2;scale=2.10/(hi.x-lo.x)
for o in objects:
 world=o.matrix_world.copy();o.parent=None;o.matrix_world.identity()
 for v in o.data.vertices:v.co=(world@v.co-center)*scale
 o.data.materials.clear()
bpy.ops.object.select_all(action='DESELECT')
for o in objects:o.select_set(True)
bpy.context.view_layer.objects.active=objects[0];bpy.ops.object.join();brain=bpy.context.object;brain.name='HRABrainFemaleV13'
# Union segmented anatomical structures into one exterior for game rendering.
# 8 mm at 2.1 m width; retain deep sulci and hemispheric fissure.
remesh=brain.modifiers.new('ExteriorUnion8mm','REMESH');remesh.mode='VOXEL';remesh.voxel_size=.008;remesh.use_smooth_shade=True
bpy.ops.object.modifier_apply(modifier=remesh.name)
dec=brain.modifiers.new('BoundedGameTopology','DECIMATE');dec.ratio=.12;bpy.ops.object.modifier_apply(modifier=dec.name)
tri=brain.modifiers.new('ExportTriangles','TRIANGULATE');bpy.ops.object.modifier_apply(modifier=tri.name)
finish(brain)
material=bpy.data.materials.new('CortexTissue');material.use_nodes=True
attribute=material.node_tree.nodes.new('ShaderNodeVertexColor');attribute.layer_name='CortexCavity'
material.node_tree.links.new(attribute.outputs['Color'],material.node_tree.nodes['Principled BSDF'].inputs['Base Color'])
brain.data.materials.append(material)
# Bake geometric cavity into COLOR, independent of lighting/camera.
bm=bmesh.new();bm.from_mesh(brain.data);bm.verts.ensure_lookup_table()
color=brain.data.color_attributes.new(name='CortexCavity',type='FLOAT_COLOR',domain='POINT')
for v in bm.verts:
 neighbors=[e.other_vert(v).co for e in v.link_edges]
 avg=sum(neighbors,Vector())/max(1,len(neighbors))
 cavity=max(0,min(1,.5+(v.co-avg).dot(v.normal)*32))
 color.data[v.index].color=(cavity,cavity,cavity,1)
bm.free()
brain.shape_key_add(name='Basis')
zlo=min(v.co.z for v in brain.data.vertices);zhi=max(v.co.z for v in brain.data.vertices)
for name,region in [('PressureLeft',-1),('PressureRight',1),('FrontalTwitch',0)]:
 key=brain.shape_key_add(name=name)
 for i,v in enumerate(brain.data.vertices):
  p=v.co;ground=max(0,min(1,(p.z-zlo-.15)/.35))
  if region:weight=math.exp(-((p.x-region*.52)/.42)**2-((p.y+.05)/.8)**2)*ground;offset=v.normal*.018*weight
  else:weight=math.exp(-((p.x+.24)/.24)**2-((p.y+.65)/.32)**2)*ground;offset=Vector((.009,0,.012))*weight
  key.data[i].co+=offset
export('brain-hra-preview')
shutil.copy2(ROOT/'artifacts/r5a-correction/hra-brain-female-v1.3.glb',SOURCE/'nih-3DPX-020959-v2-original.glb')
(SOURCE/'geometry-report.json').write_text(json.dumps(REPORT,indent=2))
print('CORRECTION_ASSETS_EXPORTED',REPORT)
