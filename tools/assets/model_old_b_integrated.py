"""One editable, site-fitted civil/pressure assembly. Blender 4.5; world metres.
Godot coordinates are converted to Blender (x,-z,y), then exported as glTF Y-up.
No runtime generator, source-scene script, lighting or excavation change.
"""
import bpy, bmesh, json, math, pathlib, tempfile
from mathutils import Vector, Matrix
ROOT=pathlib.Path(__file__).resolve().parents[2]
export_temp=ROOT/'artifacts/blender-temp';export_temp.mkdir(parents=True,exist_ok=True)
tempfile.tempdir=str(export_temp)
SOURCE=ROOT/'art_source/old_b_integrated'; OUT=ROOT/'assets/models/old_b_integrated';OUT.mkdir(parents=True,exist_ok=True)
OLD=ROOT/'docs/reviews/nihei-composition-20261015'
atlas=json.loads((OLD/'survey.json').read_text());C=Vector(atlas['center'])
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.unit_settings.system='METRIC'
objects=[];collisions=[];contacts=[];group='Civil'
def radial(a):return Vector((math.sin(a),0,-math.cos(a)))
def tangent(a):return Vector((math.cos(a),0,math.sin(a)))
from mathutils.bvhtree import BVHTree
import numpy as np
raw=np.fromfile(ROOT/'artifacts/qa/old-b-integrated/raw-survey/wall.bin',dtype='<f4').reshape(-1,3)
wall_bvh=BVHTree.FromPolygons([Vector(v) for v in raw],[(i,i+1,i+2) for i in range(0,len(raw),3)],all_triangles=True)
def wall(a,d):
    p,n,index,dist=wall_bvh.ray_cast(Vector((C.x,-d,C.z)),radial(a),250)
    if p is None:raise RuntimeError(('wall ray failed',a,d))
    return p

def at(a,d,inset):return wall(a,d)-radial(a)*inset
def B(v):return Vector((v[0],-v[2],v[1]))
def material(name,color,metal=0,rough=.8,source=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*color,1);p.inputs['Metallic'].default_value=metal;p.inputs['Roughness'].default_value=rough
    if source:
        path=ROOT/'art_source/collector_gallery/vendor'/source
        for role,socket in [('Diffuse','Base Color'),('Rough','Roughness'),('nor_gl','Normal')]:
            n=m.node_tree.nodes.new('ShaderNodeTexImage');n.image=bpy.data.images.load(str(path/(role+'.jpg')),check_existing=True)
            if role!='Diffuse':n.image.colorspace_settings.name='Non-Color'
            if role=='nor_gl':
                normal=m.node_tree.nodes.new('ShaderNodeNormalMap');normal.inputs['Strength'].default_value=.65;m.node_tree.links.new(n.outputs['Color'],normal.inputs['Color']);m.node_tree.links.new(normal.outputs['Normal'],p.inputs[socket])
            else:m.node_tree.links.new(n.outputs['Color'],p.inputs[socket])
    return m
concrete=material('Court_FormedConcrete_2p16m',(.42,.45,.43),source='concrete_wall_007')
steel=material('Court_WeatheredSteel_2m',(.28,.31,.30),.7,.7,'rusty_metal_sheet')
cast=material('Court_CastPressureIron_2m',(.20,.26,.25),.72,.67,'rusty_metal_sheet')
edge=material('Court_MachinedSteel',(.24,.27,.26),.85,.37)
joint=material('Court_RecessedJoints',(.095,.105,.10),.1,.9)
mark=material('Court_FadedOchre',(.34,.24,.10),.3,.83)

def finish(obj,name,mat,bevel=.04,repeat=2.0,convex=False):
    obj.name=name;obj['assembly']=group;obj.data.materials.append(mat);objects.append(obj)
    bpy.context.view_layer.objects.active=obj;obj.select_set(True)
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if not obj.data.uv_layers:obj.data.uv_layers.new(name='MetreUV')
    for p in obj.data.polygons:
        axes=[i for i in range(3) if i!=max(range(3),key=lambda k:abs(p.normal[k]))]
        for loop in p.loop_indices:
            q=obj.data.vertices[obj.data.loops[loop].vertex_index].co
            obj.data.uv_layers.active.data[loop].uv=(q[axes[0]]/repeat,q[axes[1]]/repeat)
    if convex:
        world=[obj.matrix_world@v.co for v in obj.data.vertices]
        collisions.append({'name':name,'vertices':[[p.x,p.z,-p.y] for p in world]})
    if bevel:
        mod=obj.modifiers.new('Authored edge radii','BEVEL');mod.width=bevel;mod.segments=3
        mod=obj.modifiers.new('Weighted fabrication normals','WEIGHTED_NORMAL');mod.keep_sharp=True
    obj.select_set(False);return obj
def mesh(name,vertices,faces,mat=concrete,bevel=.08,convex=False):
    m=bpy.data.meshes.new(name);m.from_pydata([B(v) for v in vertices],[],faces);m.update()
    bm=bmesh.new();bm.from_mesh(m);bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces));bm.to_mesh(m);bm.free();m.update()
    o=bpy.data.objects.new(name,m);bpy.context.collection.objects.link(o)
    return finish(o,name,mat,bevel,2.16 if mat==concrete else 2,convex)
def prism(name,lower,upper,mat=concrete,bevel=.08,convex=True):
    n=len(lower);faces=[tuple(reversed(range(n))),tuple(range(n,n*2))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)]
    return mesh(name,lower+upper,faces,mat,bevel,convex)
def box(name,center,size,yaw=0,mat=concrete,bevel=.04,convex=True):
    c=Vector(center);x=Vector((math.cos(yaw),0,-math.sin(yaw)));z=Vector((math.sin(yaw),0,math.cos(yaw)))
    ring=[c+x*i*size[0]/2+z*j*size[2]/2 for i,j in [(-1,-1),(-1,1),(1,1),(1,-1)]]
    return prism(name,[p-Vector((0,size[1]/2,0)) for p in ring],[p+Vector((0,size[1]/2,0)) for p in ring],mat,bevel,convex)
def beam(name,a,b,w,h,mat=steel,bevel=.025):
    a,b=Vector(a),Vector(b);y=(b-a).normalized();x=y.cross(Vector((0,1,0)))
    if x.length<.001:x=Vector((1,0,0))
    x.normalize();z=x.cross(y).normalized();ring=[x*i*w/2+z*j*h/2 for i,j in [(-1,-1),(-1,1),(1,1),(1,-1)]]
    return prism(name,[a+p for p in ring],[b+p for p in ring],mat,bevel,True)
def tube(name,a,b,r,mat=steel,n=32):
    a,b=Vector(a),Vector(b);axis=(b-a).normalized();x=axis.cross(Vector((0,1,0)))
    if x.length<.001:x=Vector((1,0,0))
    x.normalize();z=x.cross(axis).normalized();ring=[(x*math.cos(i*math.tau/n)+z*math.sin(i*math.tau/n))*r for i in range(n)]
    o=prism(name,[a+p for p in ring],[b+p for p in ring],mat,.015,True)
    # Cylindrical UVs: circumference and axial distance are actual metres.
    for poly in o.data.polygons[2:]:
        for loop in poly.loop_indices:
            idx=o.data.loops[loop].vertex_index;j,i=divmod(idx,n);u=i/n
            if poly.index==n+1 and i==0:u=1
            o.data.uv_layers.active.data[loop].uv=(u*math.tau*r/2,j*(b-a).length/2)
        poly.use_smooth=True
    return o
def rail(name,a,b):
    a,b=Vector(a),Vector(b)
    for y in [.55,1.1]:tube(name+'rail'+str(y),a+Vector((0,y,0)),b+Vector((0,y,0)),.038,mark,12)
    count=max(1,math.ceil((b-a).length/2))
    for i in range(count+1):
        p=a.lerp(b,i/count);tube(name+'post'+str(i),p,p+Vector((0,1.1,0)),.045,steel,12)

# Continuous unequal spines; broad wall webs, not detached stacks of corbels.
def rib_ring(a,d,w,front,back):
    return [at(a,d,inset)+tangent(a)*x for x,inset in [(-w/2,front),(w/2,front),(w*.58,back),(-w*.58,back)]]
for a,w in [(1.48,7.0),(1.98,4.3)]:
    for k in range(26):
        d0=10+k*4;d1=d0+4
        prism('Spine_%s_%02d'%(a,k),rib_ring(a,d1,w,27,20),rib_ring(a,d0,w,27,20),concrete,.10)
    # A broad wall-connected web at each geological interval; gaps preserve collars.
    for lo,hi in [(38,44),(53,92),(115,118)]:
        for d0 in range(lo,hi,2):
            d1=min(d0+2,hi)
            prism('KeyedWeb_%s_%s'%(a,d0),rib_ring(a,d1,w,23,-.65),rib_ring(a,d0,w,23,-.65),concrete,.065)
        d=(lo+hi)/2;p=wall(a,d)
        contacts.append(dict(name='KeyedWeb_'+str(a)+'_'+str(lo),angle=a,depth=d,wall=list(p),embedded_end=list(p+radial(a)*.65),embed_metres=.65))
    # Lower root merges into submerged wall mass rather than ending above water.
    prism('SubmergedHeel_'+str(a),rib_ring(a,118,w*1.6,28,-.65),rib_ring(a,112,w,27,20),concrete,.12)

# Recessed upper service space; crown's back is open around protected upper route.
def sector(name,a0,a1,d0,d1,front,back,material=concrete):
    count=max(1,math.ceil((a1-a0)*24))
    for j in range(count):
        x=a0+(a1-a0)*j/count;y=a0+(a1-a0)*(j+1)/count
        def ring(d):return [at(x,d,front),at(y,d,front),at(y,d,back),at(x,d,back)]
        prism(name+'_'+str(j),ring(d1),ring(d0),material,.05)
sector('UpperCrown',1.48,1.98,24,26.4,27,18)
sector('UpperCourt',1.48,1.98,38.7,41.2,27,-.55)
sector('MainCrown',1.48,1.98,53.4,56,27,-.55)
# Rear service ledge only. The open front exposes machine and its discrete bearings.
sector('RearServiceLedge',1.48,1.98,88.5,90.3,8,-.55)
for j in range(10):
    a0=1.48+.5*j/10;a1=1.48+.5*(j+1)/10
    rail('RearLedgeGuard'+str(j),at(a0,88.45,8),at(a1,88.45,8))
    rail('UpperGuard'+str(j),at(a0,38.65,27),at(a1,38.65,27))
# Deep voussoirs at both sides make the crown thickness and support legible.
for a,sign in [(1.48,1),(1.98,-1)]:
    for k in range(4):
        a0=a+sign*k*.021;a1=a+sign*(k+1)*.021
        sector('MainHaunch_%s_%s'%(a,k),min(a0,a1),max(a0,a1),55.8,62-1.4*k,26,18)

# A finite cast pressure body. Profile-derived saddles use the SAME radius function.
group='Pressure';a=1.72;origin=at(a,79.5,32);ax=radial(a);tx=tangent(a);up=Vector((0,1,0))
def machine(x,y,z):return origin+tx*x+up*y+ax*z
profile=[(-6,1.7),(-5.4,1.7),(-4.7,2.35),(-3.0,2.9),(0,3.05),(2.9,2.8),(4.7,2.1),(5.4,1.7),(6,1.7)]
def radius_at(z):
    for (z0,r0),(z1,r1) in zip(profile,profile[1:]):
        if z0<=z<=z1:return r0+(r1-r0)*(z-z0)/(z1-z0)
    raise ValueError(z)
def casing(name,prof,mat=cast):
    n=64;vertices=[machine(r*math.cos(i*math.tau/n),r*math.sin(i*math.tau/n),z) for z,r in prof for i in range(n)]
    faces=[tuple(reversed(range(n))),tuple(range((len(prof)-1)*n,len(prof)*n))]
    for j in range(len(prof)-1):
        for i in range(n):faces.append((j*n+i,j*n+(i+1)%n,(j+1)*n+(i+1)%n,(j+1)*n+i))
    o=mesh(name,vertices,faces,mat,0,False)
    for poly in o.data.polygons[2:]:
        for loop in poly.loop_indices:
            k=o.data.loops[loop].vertex_index;j,i=divmod(k,n);u=i/n
            if (poly.index-2)%64==63 and i==0:u=1
            o.data.uv_layers.active.data[loop].uv=(u*math.tau*prof[j][1]/2,prof[j][0]/2)
        poly.use_smooth=True
    for j in range(len(prof)-1):collisions.append(dict(name=name+'_segment'+str(j),vertices=[list(v) for v in vertices[j*n:(j+2)*n]]))
    return o
casing('CastPressureShell',profile)
for z in [-5.7,0,5.7]:
    r=2.12 if abs(z)>5 else 3.32
    casing('CastingFlange'+str(z),[(z-.19,r-.06),(z-.15,r),(z+.15,r),(z+.19,r-.06)],edge)
    for i in range(24):
        t=i*math.tau/24;p=machine(math.cos(t)*(r-.16),math.sin(t)*(r-.16),z)
        tube('CastingBolt',p-ax*.25,p+ax*.25,.065,edge,6)
# Two trunnion supports leave the entire space beneath the valve readable.
seating=[]
for z in [-3.8,3.8]:
    group='Civil';center=machine(0,-6.3,z)
    # Narrow pier, flared into one wall-keyed corbel. No broad front slab.
    box('BearingPlinth'+str(z),center,[5.8,5.4,2.1],-a,concrete,.09)
    root=wall(a,90)+tx*0
    foot=machine(0,-8.8,z)
    beam('WallCorbel'+str(z),foot,root+radial(a)*.65,3.7,2.6,concrete,.1)
    contacts.append(dict(name='WallCorbel'+str(z),angle=a,depth=90,wall=list(root),embedded_end=list(root+radial(a)*.65),embed_metres=.65))
    group='Pressure'
    # Each saddle inner vertex lies on the exact polygonal shell, including taper.
    for j in range(16):
        t0=math.pi+math.pi*j/16;t1=math.pi+math.pi*(j+1)/16
        ends=[]
        for zz in [z-.6,z+.6]:
            r=radius_at(zz)
            ends.append([machine(math.cos(t)*rr,math.sin(t)*rr,zz) for t,rr in [(t0,r-.015),(t1,r-.015),(t1,r+.42),(t0,r+.42)]])
        prism('FittedSaddle_%s_%s'%(z,j),ends[0],ends[1],steel,0)
    # Solid shoe meets plinth and lower arc; actual contact ring is not beveled away.
    box('SaddleShoe'+str(z),machine(0,-3.5,z),[4.4,1.9,1.5],-a,steel,.025)
    seating.append(dict(z=z,shell_radii=[radius_at(z-.6),radius_at(z+.6)],radial_interference_m=.015,nominal_gap_m=0,contact= list(machine(0,-radius_at(z),z))))
# Trunnion/actuator with a bolted yoke and a supported horizontal hydraulic ram.
for x in [-2.7,2.7]:
    tube('Trunnion',machine(x-.4,0,0),machine(x+.4,0,0),.95,cast)
beam('ActuatorLever',machine(-3.4,0,0),machine(-3.4,3.6,1.4),.7,.5,cast,.06)
tube('HydraulicRam',machine(-3.4,3.6,1.4),machine(-3.4,3.6,4.6),.45,steel)
tube('RamPiston',machine(-3.4,3.6,.5),machine(-3.4,3.6,2.0),.20,edge)
beam('RamAnchor',machine(-3.4,3.6,4.5),machine(-1.8,1.8,4.5),.4,.4,steel)

# Smooth bent pipe centreline, not sharp overlapping tubes; explicit terminal graph.
def pipe_run(name,points,r):
    pts=[Vector(p) for p in points];smooth=[pts[0]]
    for i in range(1,len(pts)-1):
        p=pts[i];u=pts[i-1]-p;v=pts[i+1]-p;trim=min(3.6,u.length*.28,v.length*.28)
        s=p+u.normalized()*trim;e=p+v.normalized()*trim
        smooth.append(s)
        for j in range(1,7):
            t=j/6;smooth.append((1-t)**2*s+2*(1-t)*t*p+t*t*e)
    smooth.append(pts[-1]);verts=[];n=24;dist=[0]
    for i,p in enumerate(smooth):
        if i:dist.append(dist[-1]+(p-smooth[i-1]).length)
        y=(smooth[min(i+1,len(smooth)-1)]-smooth[max(0,i-1)]).normalized();x=y.cross(up)
        if x.length<.001:x=tx.copy()
        x.normalize();zz=x.cross(y).normalized()
        verts.extend([p+r*(x*math.cos(j*math.tau/n)+zz*math.sin(j*math.tau/n)) for j in range(n)])
    faces=[tuple(reversed(range(n))),tuple(range((len(smooth)-1)*n,len(smooth)*n))]
    for i in range(len(smooth)-1):
        for j in range(n):faces.append((i*n+j,i*n+(j+1)%n,(i+1)*n+(j+1)%n,(i+1)*n+j))
    o=mesh(name,verts,faces,cast,0,False)
    for poly in o.data.polygons[2:]:
        for loop in poly.loop_indices:
            k=o.data.loops[loop].vertex_index;i,j=divmod(k,n);u=j/n
            if (poly.index-2)%n==n-1 and j==0:u=1
            o.data.uv_layers.active.data[loop].uv=(u*math.tau*r/2,dist[i]/2)
        poly.use_smooth=True
    for i in range(len(smooth)-1):collisions.append(dict(name=name+'_'+str(i),vertices=[list(p) for p in verts[i*n:(i+2)*n]]))
    return [list(p) for p in smooth]
feed=Vector(atlas['main_line_junctions']['68']);discharge=Vector(atlas['main_line_junctions']['89'])
flows=[]
for name,d,inset,r,endpoint in [('Intake',68,13,1.7,machine(0,0,6)),('Outlet',89,25,1.7,machine(0,0,-6))]:
    original=feed if name=='Intake' else discharge
    pts=[original]+[at(1.162+(a-1.162)*j/10,d,inset) for j in range(1,11)]+[endpoint]
    flows.append(dict(name=name,retained_endpoint=list(original),machine_endpoint=list(endpoint),centreline=pipe_run(name,pts,r)))
    for ang in [1.24,1.40,1.60]:
        # Cradle top touches the bottom of the same pressure centreline.
        p=at(ang,d,inset);q=wall(ang,d+2.2)
        beam(name+'PressureSeat'+str(ang),p-up*(r+.35),q+radial(ang)*.6,2.2,1.2,concrete,.07)
        contacts.append(dict(name=name+'PressureSeat'+str(ang),angle=ang,depth=d+2.2,wall=list(q),embedded_end=list(q+radial(ang)*.6),embed_metres=.6))
# Maintenance shelf attached to both bearing plinths, connected back to the rear ledge.
group='Maintenance'
for z in [-3.8,3.8]:
    beam('MaintenanceStringer'+str(z),machine(-4.2,-4.2,z),machine(-4.2,-9,24),.18,.4,steel)
box('InspectionDeck',machine(-4.1,-3.3,0),[1.25,.18,9.8],-a,steel,.025)
rail('InspectionGuard',machine(-4.72,-3.2,-4.8),machine(-4.72,-3.2,4.8))
for z in [-3.8,3.8]:beam('DeckBracket',machine(-4.1,-3.45,z),machine(-2,-5.8,z),.18,.22,steel)
# Caged ladder from the rear service level to the inspection deck.
for x in [-4.4,-3.75]:tube('LadderStile',machine(x,-9,5),machine(x,-2,5),.045,steel,12)
for i in range(23):tube('LadderRung',machine(-4.4,-8.9+i*.3,5),machine(-3.75,-8.9+i*.3,5),.027,steel,12)
beam('LadderLanding',machine(-4.1,-9,5),machine(-4.1,-9,25),1.3,.18,steel)
rail('LandingGuard',machine(-4.8,-8.85,5),machine(-4.8,-8.85,25))
# Authored native scale valve/gauge and service run, retaining its source UVs.
before=set(bpy.data.objects);kit=SOURCE/'vendor/modular_industrial_pipes_01'
bpy.ops.import_scene.gltf(filepath=str(kit/'modular_industrial_pipes_01_1k.gltf'))
imported=set(bpy.data.objects)-before
selected=next(o for o in imported if o.name=='modular_industrial_pipes_01_pipe08')
selected.matrix_world.translation=B(machine(-3.6,-1.9,2));selected.name='AuthoredNativeIsolationValve';selected['assembly']='Maintenance';objects.append(selected)
for o in imported:
    if o!=selected:bpy.data.objects.remove(o,do_unlink=True)
box('IsolationBracket',machine(-3.6,-2.2,2),[.4,.14,.4],-a,steel,.015)
tube('PilotFeed',machine(-3.6,-2,2),machine(-3.6,-2,4.5),.065,steel,16)
tube('PilotRise',machine(-3.6,-2,4.5),machine(-3.6,3.6,4.5),.065,steel,16)
# Housed practicals with attached local lamps added by the scene owner.
fixtures=[]
for x,y,z in [(-3.6,5.2,3.8),(-3.6,-.5,-3.8)]:
    p=machine(x,y,z);box('LampHousing',p,[1.2,.24,.35],-a,steel,.035)
    beam('LampArm',p,machine(-4.1,y,z),.09,.09,steel)
    tube('LampStanchion',machine(-4.1,-3.3,z),machine(-4.1,y,z),.065,steel,12)
    fixtures.append(dict(position=list(p-up*.18),target=list(machine(0,-3,0))))

# Editable individual objects are retained; runtime batches stay spatially bounded.
bpy.ops.object.select_all(action='DESELECT')
for o in objects:o.select_set(True)
bpy.ops.file.pack_all();bpy.ops.wm.save_as_mainfile(filepath=str(SOURCE/'old_b_integrated.blend'))
deps=bpy.context.evaluated_depsgraph_get();batches={};inventory=[]
for o in list(objects):
    evaluated=o.evaluated_get(deps);m=bpy.data.meshes.new_from_object(evaluated);n=bpy.data.objects.new(o.name+'_export',m);bpy.context.collection.objects.link(n);n.matrix_world=o.matrix_world
    corners=[o.matrix_world@Vector(v) for v in o.bound_box]
    inventory.append(dict(name=o.name,assembly=o.get('assembly'),vertices=len(m.vertices),triangles=sum(len(p.vertices)-2 for p in m.polygons),bounds_world=[list(p) for p in corners]))
    key=(o.get('assembly','Other'),int(sum(v.z for v in corners)/len(corners)//24),tuple(mat.name for mat in m.materials));batches.setdefault(key,[]).append(n)
    o.hide_set(True);o.hide_render=True
exports=[]
for k,items in batches.items():
    bpy.ops.object.select_all(action='DESELECT')
    for o in items:o.select_set(True)
    bpy.context.view_layer.objects.active=items[0];bpy.ops.object.join();obj=bpy.context.object;obj.name=k[0]+'_'+str(k[1])+'_'+k[2][0];exports.append(obj)
bpy.ops.object.select_all(action='DESELECT')
for o in exports:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(OUT/'old_b_integrated.glb'),export_format='GLB',use_selection=True,export_yup=True,export_apply=True,export_cameras=False,export_lights=False)
for name,data in [('collision-convex-parts',collisions),('rock-contacts',contacts),('authored-inventory',inventory),('machine-contacts',seating),('flow-connections',flows),('fixtures',fixtures)]:
    (SOURCE/(name+'.json')).write_text(json.dumps(data,indent=2))
print('OLD_B_EXPORT',len(objects),'parts',len(exports),'batches',sum(x['triangles'] for x in inventory),'triangles')
