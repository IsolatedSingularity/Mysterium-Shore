"""Blender 4.5.14: bounded edits to preserved, licensed R5-A anatomy.
Original sources are never overwritten. All distances are oversized game metres.
"""
import bpy,bmesh,json,math
from mathutils import Vector
from pathlib import Path
R=Path(__file__).resolve().parents[1]
OUT=R/'art_source/r5a-final';OUT.mkdir(exist_ok=True);(OUT/'.gdignore').touch()
reports=[]
def activate(o):
 bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
def audit(o):
 bm=bmesh.new();bm.from_mesh(o.data)
 bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(o.data)
 r={'mesh':o.name,'vertices':len(bm.verts),'faces':len(bm.faces),'boundary':sum(e.is_boundary for e in bm.edges),'nonmanifold':sum(not e.is_manifold for e in bm.edges)}
 bm.free();reports.append(r);assert r['nonmanifold']==0,r
 for p in o.data.polygons:p.use_smooth=True
def export(name):
 # UV2 and COLOR.b carry immutable rest coordinates through morphs and gaze.
 for o in bpy.context.scene.objects:
  if o.type!='MESH':continue
  if not o.data.uv_layers:o.data.uv_layers.new(name='UVMap')
  uv=o.data.uv_layers.get('OrganRestXZ') or o.data.uv_layers.new(name='OrganRestXZ')
  col=o.data.color_attributes.active_color
  if col is None:col=o.data.color_attributes.new(name='OrganData',type='FLOAT_COLOR',domain='POINT')
  o.data.color_attributes.active_color=col
  for v in o.data.vertices:
   rgba=list(col.data[v.index].color);rgba[2]=.5+.25*v.co.z;rgba[3]=1
   col.data[v.index].color=rgba
  for loop in o.data.loops:
   p=o.data.vertices[loop.vertex_index].co
   uv.data[loop.index].uv=(p.x,-p.y)
   if name=='brain' or 'Optic' in o.name:o.data.uv_layers[0].data[loop.index].uv=(p.x,-p.y)
 bpy.ops.wm.save_as_mainfile(filepath=str(OUT/(name+'.blend')))
 bpy.ops.export_scene.gltf(filepath=str(R/'assets/models/organs'/(name+'.glb')),export_format='GLB',export_apply=False,export_yup=True,export_morph=True,export_vertex_color='ACTIVE')

bpy.ops.wm.open_mainfile(filepath=str(R/'art_source/r5a-correction/brain-final.blend'),load_ui=False,use_scripts=False)
brain=next(o for o in bpy.context.scene.objects if o.type=='MESH');activate(brain)
brain.shape_key_clear()
bm=bmesh.new();bm.from_mesh(brain.data)
# The failed previous repair left seven wire edges and two over-connected edges.
# Collapse only connected sub-centimetre defect islands, not arbitrary sulci.
wire=[e for e in bm.edges if not e.link_faces]
bmesh.ops.delete(bm,geom=wire,context='EDGES')
bad=[e for e in bm.edges if not e.is_manifold]
remaining={v for e in bad for v in e.verts};groups=[]
while remaining:
 seed=remaining.pop();group={seed};todo=[seed]
 while todo:
  v=todo.pop()
  for e in v.link_edges:
   if e.is_manifold:continue
   w=e.other_vert(v)
   if w in remaining:remaining.remove(w);group.add(w);todo.append(w)
 groups.append(group)
repairs=[]
for group in groups:
 center=sum((v.co for v in group),Vector())/len(group)
 radius=max((v.co-center).length for v in group)
 assert radius<.025,(radius,len(group))
 repairs.append({'vertices':len(group),'radius_m':radius,'center':list(center)})
 bmesh.ops.pointmerge(bm,verts=list(group),merge_co=center)
bmesh.ops.dissolve_degenerate(bm,dist=.000001,edges=list(bm.edges))
wire=[e for e in bm.edges if not e.link_faces]
if wire:bmesh.ops.delete(bm,geom=wire,context='EDGES')
loose=[v for v in bm.verts if not v.link_faces]
if loose:bmesh.ops.delete(bm,geom=loose,context='VERTS')
bm.to_mesh(brain.data);bm.free();brain.data.update()
audit(brain)
# Small unequal regional settling; retain sulcal topology and basal contact.
low=min(v.co.z for v in brain.data.vertices)
for v in brain.data.vertices:
 p=v.co.copy();w=max(0,min(1,(p.z-low-.16)/.45))
 v.co.x+=.018*math.exp(-((p.x+.55)/.5)**2-((p.y-.2)/.7)**2)*w
 v.co.z+=.026*math.exp(-((p.x-.5)/.44)**2-((p.y+.25)/.8)**2)*w
brain.data.update()
# Recompute cavity after repair, plus a stable rest-coordinate attribute in UVs.
bm=bmesh.new();bm.from_mesh(brain.data);bm.verts.ensure_lookup_table();bm.normal_update()
col=brain.data.color_attributes.get('CortexCavity')
for v in bm.verts:
 avg=sum((e.other_vert(v).co for e in v.link_edges),Vector())/max(1,len(v.link_edges))
 cavity=max(0,min(1,.5+(v.co-avg).dot(v.normal)*38))
 col.data[v.index].color=(cavity,cavity,cavity,1)
bm.free()
brain.shape_key_add(name='Basis')
for name,region in [('PressureLeft',-1),('PressureRight',1),('FrontalTwitch',0)]:
 key=brain.shape_key_add(name=name)
 for i,v in enumerate(brain.data.vertices):
  p=v.co;ground=max(0,min(1,(p.z-low-.16)/.4))
  if region:
   w=math.exp(-((p.x-region*.52)/.40)**2-((p.y+.05)/.72)**2)*ground
   offset=v.normal*.026*w+Vector((region*.006,0,-.006))*w
  else:
   w=math.exp(-((p.x+.24)/.25)**2-((p.y+.65)/.3)**2)*ground
   offset=Vector((.012,0,.017))*w
  key.data[i].co+=offset
export('brain')

bpy.ops.wm.open_mainfile(filepath=str(R/'art_source/r5a-correction/eye.blend'),load_ui=False,use_scripts=False)
eye=bpy.data.objects['MakeHumanEyeSurface'];activate(eye)
# Correct the former egg-like posterior extension without touching iris UVs/front.
for v in eye.data.vertices:
 p=v.co
 if p.y>.20:
  t=max(0,min(1,(p.y-.20)/.64));p.y-=.255*t*t*(3-2*t)
  p.x+=.009*math.sin(p.z*8)*t;p.z+=.006*math.sin(p.x*11+1)*t
eye.data.update()
# Deliberately authored, branching posterior vascular paths projected onto sclera.
# Vertex colour R stores vessel weight, G the connective insertion collar.
col=eye.data.color_attributes.get('PosteriorAnatomy') or eye.data.color_attributes.new(name='PosteriorAnatomy',type='FLOAT_COLOR',domain='POINT')
paths=[]
for angle,length,bend in [(.2,.48,.12),(1.35,.43,-.10),(2.5,.46,.08),(3.5,.39,-.13),(4.7,.42,.12),(5.6,.40,-.08)]:
 points=[]
 for j in range(14):
  t=j/13;r=.105+length*t;a=angle+bend*math.sin(t*math.pi)+.12*t
  points.append(Vector((.09+math.cos(a)*r,-.03+math.sin(a)*r)))
 paths.append((points,.008))
 for side in [-1,1]:
  start=points[6];a=angle+side*.6
  paths.append(([start+Vector((math.cos(a),math.sin(a)))*(.018*j) for j in range(9)],.0045))
def segment(p,a,b):
 ab=b-a;return (p-(a+ab*max(0,min(1,(p-a).dot(ab)/ab.length_squared)))).length
for v in eye.data.vertices:
 p=v.co;front=max(0,min(1,(p.y-.04)/.23))
 vessel=max(math.exp(-(min(segment(Vector((p.x,p.z)),a,b) for a,b in zip(points,points[1:]))/width)**2) for points,width in paths)*front
 collar=math.exp(-((math.hypot(p.x-.09,p.z+.03)-.135)/.048)**2)*max(0,min(1,(p.y-.4)/.13))
 col.data[v.index].color=(vessel,collar,.5,1)
 v.co+=v.normal*(vessel*.002+collar*.004)
audit(eye)
old=bpy.data.objects['OpticNerveAttachment'];bpy.data.objects.remove(old,do_unlink=True)
# A short tapering dural sheath, elliptical section, folded fibres and cut distal end.
centers=[Vector(p) for p in [(.09,.53,-.03),(.10,.63,-.06),(.12,.73,-.13),(.15,.82,-.25),(.17,.87,-.40),(.18,.88,-.53)]]
radii=[.142,.117,.091,.078,.069,.063]
verts=[];faces=[];rings=41;sides=24
for j in range(rings):
 t=j/(rings-1);s=t*5;k=min(4,int(s));u=s-k;c=centers[k].lerp(centers[k+1],u)
 tangent=(centers[k+1]-centers[k]).normalized();across=Vector((1,0,0));up=tangent.cross(across).normalized()
 radius=radii[k]*(1-u)+radii[k+1]*u
 for i in range(sides):
  a=i*math.tau/sides;fold=1+.055*math.sin(a*7+t*3)+.025*math.sin(a*13-t*5)
  verts.append(c+radius*fold*(math.cos(a)*across+math.sin(a)*up*.86))
for j in range(rings-1):
 for i in range(sides):
  n=(i+1)%sides;faces.append((j*sides+i,j*sides+n,(j+1)*sides+n,(j+1)*sides+i))
faces.extend([tuple(reversed(range(sides))),tuple((rings-1)*sides+i for i in range(sides))])
mesh=bpy.data.meshes.new('AuthoredDuralSheath');mesh.from_pydata(verts,[],faces);mesh.update()
nerve=bpy.data.objects.new('OpticNerveAttachment',mesh);bpy.context.collection.objects.link(nerve)
mesh.materials.append(bpy.data.materials.new('OpticDuralTissue'))
audit(nerve)
nerve.shape_key_add(name='Basis');key=nerve.shape_key_add(name='Tension')
for i,v in enumerate(mesh.vertices):
 t=(i//sides)/(rings-1);w=math.sin(math.pi*t)**2
 key.data[i].co+=Vector((.009*w,-.008*w,.006*w))
export('eye')
(OUT/'geometry-report.json').write_text(json.dumps({'meshes':reports,'brain_local_repairs':repairs},indent=2))
print('FINAL_ANATOMY_EXPORTED',reports)
