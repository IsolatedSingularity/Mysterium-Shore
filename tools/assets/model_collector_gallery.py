"""Offline architectural authoring. Blender 4.5 LTS; metres, Z up, +Y into hall.
Run blender --background --python tools/assets/model_collector_gallery.py -- <project>.
Editable individual parts remain in .blend; evaluated, material-batched meshes in GLB.
"""
import bpy, math, sys, json
from pathlib import Path
from mathutils import Vector
R=Path(sys.argv[sys.argv.index('--')+1]); V=R/'art_source/collector_gallery/vendor'
OUT=R/'assets/models/collector_gallery'; OUT.mkdir(parents=True,exist_ok=True)
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
for col in list(bpy.data.collections):
    if col.name!='Collection': bpy.data.collections.remove(col)
bpy.context.scene.unit_settings.system='METRIC'; bpy.context.scene.unit_settings.scale_length=1
parts=[]; group='Civil'
def material(name,color,metal=0,rough=.8,asset=None,emission=0):
    m=bpy.data.materials.new(name);m.use_nodes=True;m.use_backface_culling=True
    n=m.node_tree.nodes;p=n.get('Principled BSDF');p.inputs['Base Color'].default_value=(*color,1)
    p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
    if emission:
        p.inputs['Emission Color'].default_value=(*color,1);p.inputs['Emission Strength'].default_value=emission
    if asset:
        for kind,socket in [('Diffuse','Base Color'),('Rough','Roughness'),('nor_gl','Normal')]:
            tex=n.new('ShaderNodeTexImage');tex.image=bpy.data.images.load(str(V/asset/(kind+'.jpg')),check_existing=True)
            if kind!='Diffuse':tex.image.colorspace_settings.name='Non-Color'
            if kind=='nor_gl':
                normal=n.new('ShaderNodeNormalMap');normal.inputs['Strength'].default_value=.6
                m.node_tree.links.new(tex.outputs['Color'],normal.inputs['Color']);m.node_tree.links.new(normal.outputs['Normal'],p.inputs[socket])
            elif kind=='Diffuse':
                mix=n.new('ShaderNodeMixRGB');mix.blend_type='MULTIPLY';mix.inputs[0].default_value=1;mix.inputs[2].default_value=(*color,1)
                m.node_tree.links.new(tex.outputs['Color'],mix.inputs[1]);m.node_tree.links.new(mix.outputs[0],p.inputs[socket])
                # glTF supports texture with a base-color factor, not arbitrary nodes.
                m.node_tree.links.new(tex.outputs['Color'],p.inputs[socket]);p.inputs[socket].default_value=(*color,1)
            else:m.node_tree.links.new(tex.outputs['Color'],p.inputs[socket])
    return m
concrete=material('Concrete_CC0_2.2m',(.78,.81,.79),asset='concrete_wall_007')
steel=material('Aged_steel_CC0_2m',(.22,.30,.30),.65,.7,'rusty_metal_sheet')
paint=material('Pressure_housing_faded_oxide',(.24,.32,.30),.42,.74,'rusty_metal_sheet')
edge=material('Machined_flange_edges',(.22,.24,.24),.8,.45)
dark=material('Recess_and_gaskets',(.055,.067,.067),.1,.95)
yellow=material('Oxide_maintenance_marking',(.40,.23,.075),.2,.8)
lamp=material('Warm_service_glass',(.8,.65,.40),0,.45,emission=2)
def finish(o,name,mat,bevel=0,uv=2.2):
    o.name=name;o['assembly']=group; o.data.materials.append(mat);parts.append(o)
    bpy.context.view_layer.objects.active=o;o.select_set(True)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if bevel:
        mod=o.modifiers.new('Fabricated edge radii','BEVEL');mod.width=bevel;mod.segments=2
        mod=o.modifiers.new('Area-weighted corner normals','WEIGHTED_NORMAL');mod.keep_sharp=True;mod.weight=40
    if not o.data.uv_layers:o.data.uv_layers.new(name='UVMap')
    for poly in o.data.polygons:
        axis=max(range(3),key=lambda i:abs(poly.normal[i])); axes=[i for i in range(3) if i!=axis]
        for loop in poly.loop_indices:
            co=o.data.vertices[o.data.loops[loop].vertex_index].co
            o.data.uv_layers.active.data[loop].uv=(co[axes[0]]/uv,co[axes[1]]/uv)
    o.select_set(False);return o
def box(name,loc,size,mat=concrete,b=.06):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc);o=bpy.context.object;o.dimensions=size
    return finish(o,name,mat,b)
def mesh(name,verts,faces,mat,b=0):
    m=bpy.data.meshes.new(name);m.from_pydata(verts,[],faces);m.update()
    o=bpy.data.objects.new(name,m);bpy.context.collection.objects.link(o)
    return finish(o,name,mat,b)
def profile(name,outline,y0,y1,mat=concrete,b=.08):
    # X/Z polygon extruded through depth, inspectable profile rather than scaled cube.
    n=len(outline);verts=[(x,y,z) for y in [y0,y1] for x,z in outline]
    faces=[tuple(reversed(range(n))),tuple(range(n,n*2))]
    faces += [(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(name,verts,faces,mat,b)
def tube(name,a,b,r,mat=steel,n=24):
    a,b=Vector(a),Vector(b);bpy.ops.mesh.primitive_cylinder_add(vertices=n,radius=r,depth=(b-a).length,location=(a+b)/2)
    o=bpy.context.object;o.rotation_euler=(b-a).to_track_quat('Z','Y').to_euler()
    return finish(o,name,mat,.015,2)
def lathe(name,rings,z=8,mat=paint,n=64):
    verts=[(r*math.cos(i*math.tau/n),y,z+r*math.sin(i*math.tau/n)) for y,r in rings for i in range(n)]
    faces=[]
    for j in range(len(rings)-1):
        for i in range(n):faces.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
    faces.extend([tuple(reversed(range(n))),tuple(range((len(rings)-1)*n,len(rings)*n))])
    o=mesh(name,verts,faces,mat,.035)
    for p in o.data.polygons:
        p.use_smooth=p.index<len(faces)-2
        for loop in p.loop_indices:
            v=o.data.loops[loop].vertex_index;j,i=divmod(v,n)
            o.data.uv_layers.active.data[loop].uv=(i/n*math.tau*rings[j][1]/2,rings[j][0]/2)
    return o
def ring(name,y,r,thick,z=8,mat=edge,bolts=32):
    lathe(name,[(y-thick/2,r*.88),(y-thick/2,r),(y+thick/2,r),(y+thick/2,r*.88)],z,mat)
    for i in range(bolts):
        a=i*math.tau/bolts;x=math.cos(a)*r*.94;zz=z+math.sin(a)*r*.94
        tube(name+'_stud', (x,y-thick/2-.09,zz),(x,y+thick/2+.09,zz),.095,edge,6)
def ibeam(name,a,b,w=.55,h=.85):
    a,b=Vector(a),Vector(b);length=(b-a).length
    o=profile(name,[(-w/2,-h/2),(w/2,-h/2),(w/2,-h/2+.10),(.075,-h/2+.10),(.075,h/2-.10),(w/2,h/2-.10),(w/2,h/2),(-w/2,h/2),(-w/2,h/2-.10),(-.075,h/2-.10),(-.075,-h/2+.10),(-w/2,-h/2+.10)],-length/2,length/2,steel,.018)
    o.location=(a+b)/2;o.rotation_euler=(b-a).to_track_quat('Y','Z').to_euler();return o
def boolean_cylinder(o,loc,r,depth,axis='Y'):
    bpy.ops.mesh.primitive_cylinder_add(vertices=64,radius=r,depth=depth,location=loc)
    cutter=bpy.context.object
    if axis=='Y':cutter.rotation_euler[0]=math.pi/2
    bpy.context.view_layer.objects.active=o
    mod=o.modifiers.new('Bored penetration','BOOLEAN');mod.operation='DIFFERENCE';mod.object=cutter
    bpy.ops.object.modifier_apply(modifier=mod.name);bpy.data.objects.remove(cutter,do_unlink=True)

# Deep civil portal. Unequal abutment profiles and nested openings provide mass.
profile('West stepped abutment',[(-16,-2),(-8.7,-2),(-8.7,19),(-7.3,22),(-7.3,27),(-10,31),(-16,31)],-1,6)
profile('East battered abutment',[(8.7,-2),(16,-2),(16,31),(11.5,31),(8.7,25)],0,9)
profile('Portal transfer lintel',[(-10.5,25),(-7.2,22),(7.2,22),(10.5,26),(11.5,31),(-11.5,31)],-1,6)
profile('Second recessed portal',[(-9,22),(-7,20),(7,20),(9,22),(9,25),(-9,25)],7,9)
box('Inertia raft',(0,12,-1.25),(31,30,2.5))
box('Deep floor reveal',(0,-1,-.35),(23,1.4,.7),edge)
# Concrete construction lifts and joints: narrow shadow gaps, not painted giant tiles.
for side in [-1,1]:
    for j in range(5):
        for row in range(5):
            y=8.2+j*4;z=2.65+row*5.0
            box('Liner lift %d %d %d'%(side,j,row),(side*(13.7 if side<0 else 14.2),y,z),(2.2,3.94,4.92),concrete,.06)
    for y in [7,15,23]:
        profile('Bearing pilaster',[(side*12.7,0),(side*10.8,0),(side*10.8,16),(side*9.9,17.2),(side*9.9,20.4),(side*12.7,20.4)],y-.9,y+.9)
        box('Crane corbel',(side*7.9,y,18.8),(5.6,1.8,1.4))
        profile('Corbel haunch',[(side*10.8,15),(side*6.4,18.2),(side*10.8,18.2)],y-.7,y+.7)
for y in [8,16,24]:
    profile('Coffered roof rib',[(-14,27),(-9,29),(9,29),(14,27),(14,31),(-14,31)],y-.6,y+.6)
box('Roof vault crown',(0,18,31),(28,24,1.6))
back=box('Bored rear bulkhead',(0,28,13),(29,4,28))
boolean_cylinder(back,(0,28,8),2.9,8)
for x in [-10,-5,5,10]:box('Bulkhead seam',(x,25.98,13),(.055,.03,26),dark,0)
for z in [5,10,15,20]:
    for x in [-12.5,12.5]:box('Portal pour seam',(x,-1.025,z),(5,.025,.035),dark,0)
box('Lintel pour seam',(0,-1.025,27),(21,.025,.035),dark,0)
# Small tie pockets along exposed vertical faces, controlled detail only at seams.
for x in [-14,-11,11.3,14]:
    for z in [3,8,13,18,23,28]:box('Form tie recess',(x,-1.08,z),(.15,.06,.15),dark,.015)

group='PressureAssembly'
# Distinct bell-shaped cast valve body, segmented reducers and thick bolted split.
lathe('Upstream embedded reducer',[(17.0,3.15),(19.0,2.7),(25.9,2.7),(29.2,2.7)])
lathe('Cast collector housing',[(6,2.75),(7.1,3.15),(8.0,4.25),(10,4.65),(12.8,4.65),(15.0,4.25),(16,3.15),(17,3.15)])
ring('Main parting flange A',10.8,5.0,.45,bolts=48)
ring('Main parting flange B',11.32,5.0,.45,bolts=48)
ring('Inlet expansion flange',19.2,3.15,.35,bolts=32)
ring('Outlet locking flange',6.3,3.2,.42,bolts=32)
lathe('Downstream spool',[(1.3,2.7),(5.8,2.7),(6,2.75)])
# Curved pressure outlet sinks into the civil pressure socket, never ends in air.
verts=[];faces=[];n=48;steps=16
for j in range(steps+1):
    a=j/steps*math.pi/2;y=1.3-5*math.sin(a);zz=8-5*(1-math.cos(a))
    for k in range(n):
        t=k*math.tau/n;verts.append((2.7*math.cos(t),y+2.7*math.sin(t)*math.sin(a),zz+2.7*math.sin(t)*math.cos(a)))
for j in range(steps):
    for k in range(n):faces.append((j*n+k,j*n+(k+1)%n,(j+1)*n+(k+1)%n,(j+1)*n+k))
mesh('Segmented downward pressure elbow',verts,faces,paint,.02)
tube('Buried downward pressure outlet',(0,-3.7,3),(0,-3.7,-2),2.7,paint,64)
socket=box('Pressure socket block',(0,-3.7,-.4),(9,9,2.8),concrete,.16)
boolean_cylinder(socket,(0,-3.7,1.2),2.8,7,'Z')
# Radial cast ribs around shell, avoiding the cover/actuator side.
for k in range(12):
    a=k*math.tau/12
    o=profile('Cast longitudinal rib',[(-.12,3.6),(.12,3.6),(.12,4.8),(-.12,4.8)],8.2,14.7,paint,.045)
    # Profile's z is relative to housing axis.
    for v in o.data.vertices:
        x,z=v.co.x,v.co.z;v.co.x=x*math.cos(a)-z*math.sin(a);v.co.z=8+x*math.sin(a)+z*math.cos(a)
for side in [-1,1]:
    tube('Trunnion boss',(side*3.8,12,8),(side*5.3,12,8),1.5,paint,48)
    tube('Trunnion inspection cover',(side*5.3,12,8),(side*5.55,12,8),1.65,edge,48)
    for k in range(16):
        a=k*math.tau/16;tube('Cover hex bolt',(side*5.53,12+1.43*math.cos(a),8+1.43*math.sin(a)),(side*5.7,12+1.43*math.cos(a),8+1.43*math.sin(a)),.085,edge,6)
# Custom saddles conform to pressure shell and transfer load into inertia blocks.
for y in [8.3,15.1]:
    outline=[(-4.8,1.9),(4.8,1.9),(4.8,6.5)]
    outline += [(4.35*math.cos(a),8+4.35*math.sin(a)) for a in [(-.35-i*(math.pi-.7)/20) for i in range(21)]]
    outline += [(-4.8,6.5)]
    profile('Contoured pressure saddle',outline,y-.6,y+.6,steel,.07)
    box('Saddle foundation',(0,y,.9),(10.5,3.2,1.8),concrete,.15)
    box('Saddle bearing plate',(0,y,1.95),(10,2.3,.25),edge,.03)
    for x in [-4.3,4.3]:
        for dy in [-.8,.8]:tube('Foundation anchor',(x,y+dy,1.8),(x,y+dy,2.3),.15,edge,6)
# Actuator is offset and legible against the round pressure shell.
box('Actuator pedestal',(7,12,3),(2.4,3,6),concrete,.12)
tube('Hydraulic cylinder',(6.8,12,6.1),(6.8,12,9.8),.55,paint,32)
tube('Actuator polished piston',(6.8,12,9.8),(6.8,12,11.8),.19,edge,24)
profile('Trunnion lever',[(5.3,8),(5.7,7.7),(7.25,11.6),(6.7,12)],11.72,12.28,steel,.05)
for y in [10.8,13.2]:tube('Actuator service return',(7.5,y,2),(7.5,y,9),.06,steel,12)

group='ServiceSteel'
for side in [-1,1]:
    x=side*5.9
    ibeam('Continuous crane runway',(x,6,20),(x,26,20),.65,1.0)
    box('Runway rail head',(x,16,20.56),(.12,20,.13),edge,.015)
    for y in [6,26]:
        box('Runway stop block',(x,y,20.8),(.55,.35,.7),yellow,.03)
        box('Runway end plate',(x,y,20),(.85,.16,1.2),steel,.02)
    for y in [7,15,23]:
        box('Bearing pad',(x,y,19.4),(.9,1.1,.2),edge,.015)
        for dx in [-.35,.35]:tube('Runway anchor bolt',(x+dx,y,19.25),(x+dx,y,19.65),.075,edge,6)
    # Narrow accessible-by-maintenance-only side platform, on brackets.
    box('Inspection deck',(side*8.7,15,4.1),(2,17,.22),steel,.025)
    for y in [7,11,15,19,23]:
        ibeam('Deck bearer',(side*12.5,y,3.8),(side*7.6,y,3.8),.18,.32)
        ibeam('Deck knee brace',(side*12.5,y,1.8),(side*7.6,y,3.8),.13,.22)
        tube('Human guard post',(side*7.65,y,4.2),(side*7.65,y,5.3),.035,steel,10)
    for h in [4.72,5.3]:tube('Human guard rail',(side*7.65,6.7,h),(side*7.65,23.3,h),.035,steel,10)
    box('Deck toe board',(side*7.65,15,4.25),(.05,17,.17),yellow,.012)
    # Cross bracing lies in side-wall plane and ends on explicit gusset plates.
    for ya,yb in [(7,15),(15,23)]:
        ibeam('Bay diagonal',(side*12.4,ya,6),(side*12.4,yb,16),.22,.30)
        for yy,zz in [(ya,6),(yb,16)]:
            box('Bolted gusset',(side*12.4,yy,zz),(.18,1.1,1.3),steel,.03)
    # Joined narrow service lines with end sockets in enclosure.
    for z in [7,7.45,7.8]:
        tube('Wall service run',(side*12.35,6,z),(side*12.35,26,z),.07,steel,12)
        for y in [7,15,23]:box('Service clamp',(side*12.35,y,z),(.24,.10,.24),edge,.01)
for y in [7,23]:ibeam('Upper transverse tie',(-10.5,y,23.3),(10.5,y,23.3),.3,.6)
# 0.6 m wide ladder, rungs 0.28 m apart; source scale remains human.
for y in [9.6,10.2]:tube('Inspection ladder stile',(-9.8,y,.1),(-9.8,y,5.2),.035,steel,12)
for i in range(18):tube('Inspection ladder rung',(-9.8,9.6,.25+i*.28),(-9.8,10.2,.25+i*.28),.025,steel,10)
for x,y,z in [(-10,8,22),(10,18,22),(-9,25,12)]:
    box('Practical lamp housing',(x,y,z),(1.5,.5,.3),steel,.035)
    box('Practical lamp glass',(x,y,z-.16),(1.2,.34,.08),lamp,.015)
# Small civil stencil cast as geometry; visible scale, not filler text.
for text,loc,size in [('C / 06',(-13,-1.12,21),1.3),('PRESSURE COLLECTOR',(-13,-1.13,19.5),.32)]:
    curve=bpy.data.curves.new('Civil stencil','FONT');curve.body=text;curve.size=size;curve.extrude=.001
    o=bpy.data.objects.new('Civil stencil',curve);bpy.context.collection.objects.link(o);o.location=loc;o.rotation_euler=(math.pi/2,0,0)
    bpy.context.view_layer.objects.active=o;o.select_set(True);bpy.ops.object.convert(target='MESH');o=bpy.context.object
    finish(o,'Civil stencil',yellow,0)

# Sourced crane, preserved dimensions. Inspect bounds and place wheel seats on rails.
before=set(bpy.data.objects)
bpy.ops.import_scene.gltf(filepath=str(V/'overhead_crane/overhead_crane_1k.gltf'))
crane=[o for o in bpy.data.objects if o not in before and o.type=='MESH']
points=[o.matrix_world@Vector(c) for o in crane for c in o.bound_box]
lo=Vector(tuple(min(p[i] for p in points) for i in range(3)));hi=Vector(tuple(max(p[i] for p in points) for i in range(3)))
print('CRANE_SOURCE_BOUNDS',tuple(lo),tuple(hi),'SIZE',tuple(hi-lo),flush=True)
# Source is X across span. Main assembly stays at 1:1 scale; floor at hoist minimum.
offset=Vector((-(lo.x+hi.x)/2,16-(lo.y+hi.y)/2,20.65-hi.z+.7))
for o in crane:
    world=o.matrix_world.copy();o.parent=None;o.matrix_world=world;o.location+=offset
    o['assembly']='SourcedCrane';parts.append(o)
    for m in o.data.materials:
        if m:m.use_backface_culling=True

# Pack editable sources; no runtime Blender requirement.
bpy.ops.object.select_all(action='DESELECT')
for o in parts:
    for mod in o.modifiers:
        if mod.type=='BEVEL':mod.affect='EDGES'
for img in bpy.data.images:
    if img.source=='FILE':img.pack()
source=R/'art_source/collector_gallery/collector_gallery.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(source))
# Evaluated duplicates batched by assembly and material, retaining originals in blend.
deps=bpy.context.evaluated_depsgraph_get();batches={}
for o in parts:
    evaluated=o.evaluated_get(deps);m=bpy.data.meshes.new_from_object(evaluated,depsgraph=deps)
    dup=bpy.data.objects.new(o.name+'_export',m);bpy.context.collection.objects.link(dup);dup.matrix_world=o.matrix_world.copy()
    batches.setdefault(o.get('assembly','SourcedCrane'),[]).append(dup)
export=[]
for key,objects in batches.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:o.select_set(True)
    bpy.context.view_layer.objects.active=objects[0];bpy.ops.object.join();obj=bpy.context.object;obj.name=key
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    mod=obj.modifiers.new('Explicit triangle topology','TRIANGULATE');bpy.ops.object.modifier_apply(modifier=mod.name)
    export.append(obj)
bpy.ops.object.select_all(action='DESELECT')
for o in export:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT/'collector_gallery.glb'),export_format='GLB',use_selection=True,export_apply=True,export_yup=True,export_texcoords=True,export_normals=True,export_tangents=True,export_materials='EXPORT',export_cameras=False,export_lights=False)
report={'blender':bpy.app.version_string,'units':'metres','source_axes':'X tangent, Y into cavity, Z up','export':'glTF Y up','source_objects':len(parts),'batches':{o.name:{'vertices':len(o.data.vertices),'triangles':len(o.data.polygons),'materials':[m.name for m in o.data.materials]} for o in export},'crane_source_bounds':[list(lo),list(hi)],'crane_scale':1,'crane_offset':list(offset)}
(R/'docs/reviews/collector-gallery-20261014/modeling.json').write_text(json.dumps(report,indent=2))
print('GALLERY_EXPORTED',json.dumps(report),flush=True)
