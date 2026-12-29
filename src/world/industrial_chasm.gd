extends Node3D
## Site-specific civil and service assemblies. No route/collision owner here.
## All supports terminate on triangles of the existing rendered excavation.
const BAY_ANGLES := [0.48,1.22,2.05,2.86,3.62,4.43,5.22,5.92]
const TIERS := [18.0,43.0,70.0,99.0]
const PIPE_RADII := [1.7,0.72,0.38]
var _abyss: ShoreAbyss
var _faces: PackedVector3Array
var _face_buckets: Dictionary = {}
var _surfaces: Array[SurfaceTool]=[]
var _materials: Array[Material]=[]
var mounts: Array[Dictionary]=[]
var sources: Array[Vector3]=[]
var _unit_box := BoxMesh.new()
var _unit_pipe := CylinderMesh.new()
var _root: Node3D

func build(abyss: ShoreAbyss) -> void:
	name="IndustrialInstallation"; _abyss=abyss
	_faces=(abyss.get_node("ExcavatedFacing") as MeshInstance3D).mesh.get_faces()
	_face_buckets.clear()
	for i in range(0,_faces.size(),3):
		var lo := int(floor((minf(_faces[i].y,minf(_faces[i+1].y,_faces[i+2].y))-0.01)/5.0))
		var hi := int(floor((maxf(_faces[i].y,maxf(_faces[i+1].y,_faces[i+2].y))+0.01)/5.0))
		for b in range(lo,hi+1):
			if not _face_buckets.has(b): _face_buckets[b]=[]
			(_face_buckets[b] as Array).append(i)
	_unit_box.size=Vector3.ONE
	_unit_pipe.top_radius=1; _unit_pipe.bottom_radius=1; _unit_pipe.height=1
	_unit_pipe.radial_segments=12; _unit_pipe.rings=1
	for color in [Color("555c5c"),Color("354950"),Color("655344"),Color("252d30")]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color=color; mat.roughness=0.72; mat.metallic=0.48
		# Match the excavation material's fog policy; leave world fog untouched.
		mat.disable_fog=true
		mat.uv1_triplanar=true; mat.uv1_scale=Vector3.ONE*0.3
		_materials.append(mat)
	_materials[0].metallic=0.0
	_materials[0].albedo_color=Color("646d70")
	for i in BAY_ANGLES.size():
		_begin("PressureBay%02d"%i)
		_pressure_bay(BAY_ANGLES[i],i)
		_finish()
	for i in TIERS.size():
		_begin("CollectorTier%02d"%i)
		_collector(TIERS[i],i)
		_finish()
	for spec in [Vector3(0.72,2.45,26),Vector3(3.85,5.55,58),Vector3(2.68,4.23,88)]:
		_begin("SuspendedServiceBridge")
		_bridge(spec.x,spec.y,spec.z)
		_finish()
	_begin("LowerPressureHall")
	for a in [0.48,1.22,3.62]: _machine(a)
	_finish()
	_faces.clear()
	_face_buckets.clear()

func _begin(label: String) -> void:
	_root=Node3D.new(); _root.name=label; add_child(_root)
	_surfaces=[]
	for i in _materials.size():
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); _surfaces.append(st)

func _finish() -> void:
	for i in _surfaces.size():
		var mesh := _surfaces[i].commit()
		if mesh==null or mesh.get_surface_count()==0: continue
		var node := MeshInstance3D.new(); node.name="Concrete" if i==0 else "Services%d"%i
		node.mesh=mesh; node.material_override=_materials[i]
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.visibility_range_end=195.0
		_root.add_child(node)

func _radial(a: float) -> Vector3: return Vector3(sin(a),0,-cos(a))

func _wall(a: float,d: float) -> Vector3:
	# Ray against actual rendered mesh, including localized mouth geometry.
	var start := ShoreAbyss.CENTER+Vector3.DOWN*d
	var end := start+_radial(a)*130.0
	var best := end
	var best_dist := start.distance_squared_to(best)
	var bucket := int(floor(-d/5.0))
	for i in _face_buckets.get(bucket,[]):
		var lo := minf(_faces[i].y,minf(_faces[i+1].y,_faces[i+2].y))
		var hi := maxf(_faces[i].y,maxf(_faces[i+1].y,_faces[i+2].y))
		if -d<lo-0.01 or -d>hi+0.01: continue
		var hit: Variant=Geometry3D.segment_intersects_triangle(start,end,_faces[i],_faces[i+1],_faces[i+2])
		if hit!=null:
			var dist := start.distance_squared_to(hit)
			if dist<best_dist: best=hit; best_dist=dist
	return best

func _at(a: float,d: float,inset: float) -> Vector3:
	return _abyss.wall_point(a,d)-_radial(a)*inset

func _box(at: Vector3,size: Vector3,mat: int,angle := 0.0) -> void:
	_surfaces[mat].append_from(_unit_box,0,Transform3D(Basis(Vector3.UP,-angle)*Basis.from_scale(size),at))

func _beam(a: Vector3,b: Vector3,width: float,height: float,mat: int) -> void:
	var direction := b-a
	var up := Vector3.RIGHT if absf(direction.normalized().dot(Vector3.UP))>0.98 else Vector3.UP
	_surfaces[mat].append_from(_unit_box,0,Transform3D(Basis.looking_at(direction,up)*Basis.from_scale(Vector3(width,height,direction.length())),(a+b)*0.5))

func _pipe(a: Vector3,b: Vector3,radius: float,mat := 1) -> void:
	var y := (b-a).normalized()
	var x := y.cross(Vector3.UP).normalized() if absf(y.y)<0.98 else Vector3.RIGHT
	var basis := Basis(x,y,x.cross(y))*Basis.from_scale(Vector3(radius,a.distance_to(b),radius))
	_surfaces[mat].append_from(_unit_pipe,0,Transform3D(basis,(a+b)*0.5))

func _flange(at: Vector3,axis: Vector3,r: float) -> void:
	_pipe(at-axis*0.14,at+axis*0.14,r*1.22,2)
	var u := axis.cross(Vector3.UP).normalized() if absf(axis.y)<0.98 else Vector3.RIGHT
	var v := axis.cross(u)
	for j in 8:
		var p := at+(u*cos(j*TAU/8.0)+v*sin(j*TAU/8.0))*r*1.08
		_pipe(p-axis*0.19,p+axis*0.19,maxf(0.055,r*0.045),3)

func _mount(a: float,d: float,p: Vector3) -> void:
	# Relocate a whole bracket below the route, preserving its mounting logic.
	# Never clip random triangles out of a finished support to obtain clearance.
	var original_d := d
	var wall := _wall(a,d)
	while not _clear_crossing(wall,p,0.6) or not _clear_crossing(wall+Vector3.DOWN*1.8,p,0.4):
		d+=4.0; p+=Vector3.DOWN*4.0
		if d-original_d>20: push_error("Industrial bracket cannot clear gallery"); return
		wall=_wall(a,d)
	_box(wall,Vector3(1.4,1.8,0.5),2,a)
	_beam(wall,p,0.38,0.48,2)
	_beam(wall+Vector3.DOWN*1.8,p,0.18,0.22,2)
	mounts.append({"wall":wall,"end":p,"angle":a,"depth":d})

func _clear_crossing(a: Vector3,b: Vector3,margin: float) -> bool:
	for route in _abyss._route.route_points:
		var closest := Geometry3D.get_closest_point_to_segment(route+Vector3.UP, a,b)
		var delta: Vector3 = closest-route
		if Vector2(delta.x,delta.z).length()<2.9+margin and delta.y> -0.55-margin and delta.y<2.3+margin: return false
	return true

func _pressure_bay(a: float,index: int) -> void:
	# Paired reinforced pylons, with breaks at gallery height to retain clearance.
	for d in TIERS:
		var p := _at(a,d,9.5)
		for side in [-1.0,1.0]:
			var b: float = a+side*0.075
			var foot := _at(b,d+9.0,9.5); var crown := _at(b,d-9.0,9.5)
			_beam(foot,crown,2.7,2.8,0)
			_mount(b,d+7.0,foot+Vector3.UP*2)
		_beam(_at(a-0.085,d-8,9.5),_at(a+0.085,d-8,9.5),2.8,3.2,0)
		# Recessed cassette panel and ribs create depth behind services.
		var back := _wall(a,d)-_radial(a)*0.3
		_box(back,Vector3(9.0,12.0,0.65),0,a)
		for rib in [-3.6,0.0,3.6]:
			var tangent := Vector3(cos(a),0,sin(a))
			_box(back+tangent*rib-_radial(a)*0.6,Vector3(0.28,12,0.55),2,a)
		# Gallery/view cutouts: route proximity is resolved per assembly below.
		_fixture(p+Vector3.UP*5.5,index%3==0)
	# Continuous penstock rack from rock inlet to drowned pump manifold.
	for run in 3:
		var b := a+(run-1)*0.058
		var r: float=PIPE_RADII[run]
		var points: Array[Vector3]=[]
		for step in 25: points.append(_at(b,6.0+step*4.5,12.5+run*1.4))
		# Inlets terminate above the gallery, then turn down inside the service rack.
		var inlet_depth := 2.0
		var elbow := _at(b,inlet_depth,12.5+run*1.4)
		var inlet := _wall(b,inlet_depth)+_radial(b)*1.2
		_pipe(inlet,elbow,r); _pipe(elbow,points[0],r); _flange(elbow,_radial(b),r)
		for j in points.size()-1:
			_pipe(points[j],points[j+1],r)
			if j%2==0:
				_flange(points[j],(points[j+1]-points[j]).normalized(),r)
				if run==0: _mount(b,-points[j].y,points[j])
		var end := points[-1]
		_pipe(end,end+Vector3.DOWN*9,r)
		if run==0: sources.append(points[12])

func _collector(d: float,tier: int) -> void:
	# Continuous perimeter collector, inside the gallery radius and vertically
	# separated. Each rack feeds pressure bays; the middle tier has doubled services.
	var count := 96
	for j in count:
		var a := TAU*j/count; var b := TAU*(j+1)/count
		for run in (5 if tier==1 or tier==2 else 3):
			var depth := d+run*1.15
			var p := _at(a,depth,18.0); var q := _at(b,depth,18.0)
			_pipe(p,q,0.48 if run==0 else 0.20,1 if run%2==0 else 2)
			if j%4==0: _flange(p,(q-p).normalized(),0.48 if run==0 else 0.20)
		if j%3==0:
			_mount(a,d+7,_at(a,d+7,19))
		# Cable ladders: two rails, cross rungs, four cable bundles on each rung.
		var p := _at(a,d-2,15); var q := _at(b,d-2,15)
		var outward := _radial(a)
		for edge in [-0.75,0.75]: _beam(p+outward*edge,q+_radial(b)*edge,0.12,0.24,2)
		for fraction in [0.0,0.33,0.66]:
			var mid := p.lerp(q,fraction)
			_beam(mid-outward*0.75,mid+outward*0.75,0.08,0.08,2)
		for cable in 4:
			var offset := -0.48+cable*0.32
			_pipe(p+outward*offset+Vector3.UP*0.10,q+_radial(b)*offset+Vector3.UP*0.10,0.08,3)
	for a in BAY_ANGLES:
		_pipe(_at(a,d,18),_at(a,d,12.5),0.48)
		# Electrical termination cabinet mounted directly at the tray junction.
		var p := _at(a,d-2,15)
		_box(p+Vector3.UP,Vector3(1.6,2.0,0.65),1,a)
		_box(p+Vector3.UP-_radial(a)*0.35,Vector3(1.42,1.8,0.04),2,a)
		for k in 3: _pipe(p+Vector3(cos(a),0,sin(a))*(k-1)*0.3,p+Vector3.UP*0.6+Vector3(cos(a),0,sin(a))*(k-1)*0.3,0.09,3)

func _bridge(a: float,b: float,d: float) -> void:
	var p := _at(a,d,18); var q := _at(b,d,18)
	var side := (q-p).normalized().cross(Vector3.UP)
	_beam(p,q,3.2,0.45,0)
	for sign_side in [-1.0,1.0]:
		var x: Vector3 = p+side*1.6*sign_side; var y: Vector3 = q+side*1.6*sign_side
		_beam(x,y,0.25,1.0,2)
		_beam(x+Vector3.UP*1.3,y+Vector3.UP*1.3,0.07,0.07,2)
		for j in 14:
			var u := x.lerp(y,j/14.0); var v := x.lerp(y,(j+1)/14.0)
			_beam(u,v+Vector3.DOWN*3,0.16,0.2,2)
			_beam(u+Vector3.DOWN*3,v,0.16,0.2,2)
			_beam(u,u+Vector3.UP*1.3,0.07,0.07,2)
		_beam(x+Vector3.DOWN*3,y+Vector3.DOWN*3,0.24,0.4,2)
	_pipe(p+Vector3.UP*2.2,q+Vector3.UP*2.2,0.65)
	for endpoint in [p,q]:
		var angle := atan2(endpoint.x,ShoreAbyss.CENTER.z-endpoint.z)
		_mount(angle,d,endpoint)
	sources.append(p.lerp(q,0.6))

func _machine(a: float) -> void:
	var p := _at(a,111,17)
	_box(p+Vector3.DOWN*5,Vector3(13,5,13),0,a)
	_pipe(p+Vector3.DOWN*4,p+Vector3.UP*7,5.5,1)
	for h in [-3.0,0.0,6.5]: _flange(p+Vector3.UP*h,Vector3.UP,5.5)
	for j in 12:
		var direction := _radial(j*TAU/12)
		_beam(p+direction*5.5+Vector3.DOWN*3,p+direction*5.5+Vector3.UP*6.4,0.2,0.35,2)
	_pipe(_at(a,111,12.5),p,1.7)
	_pipe(p+Vector3.DOWN*7,p+Vector3.DOWN*19,2.8)
	_fixture(p+Vector3.UP*8,false)
	sources.append(p)

func _fixture(at: Vector3,amber: bool) -> void:
	_box(at,Vector3(1.4,0.4,0.5),3)
	var glow := StandardMaterial3D.new(); glow.albedo_color=Color("bd915e") if amber else Color("8eafb5")
	glow.emission_enabled=true; glow.emission=glow.albedo_color; glow.emission_energy_multiplier=1.5
	var mesh := BoxMesh.new(); mesh.size=Vector3(0.9,0.16,0.3)
	var lamp := MeshInstance3D.new(); lamp.mesh=mesh; lamp.material_override=glow; lamp.position=at+Vector3.DOWN*0.22; _root.add_child(lamp)
	var light := OmniLight3D.new(); light.position=at+Vector3.DOWN; light.light_color=glow.albedo_color
	light.light_energy=2.2; light.omni_range=22; light.shadow_enabled=false; _root.add_child(light)
