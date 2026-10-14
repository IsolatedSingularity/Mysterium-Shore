extends Node3D
## Authored civil pressure spine, lateral transfer hall and lower distribution.
var _abyss: ShoreAbyss
var _faces: PackedVector3Array
var _surfaces: Array[SurfaceTool]=[]
var _materials: Array[Material]=[]
var sources: Array[Vector3]=[]
var connections: Array[Dictionary]=[]
var _unit_box := BoxMesh.new()
var _unit_pipe := CylinderMesh.new()
var _root: Node3D

func build(abyss: ShoreAbyss) -> void:
	name="IndustrialInstallation"; _abyss=abyss
	_faces=(abyss.get_node("ExcavatedFacing") as MeshInstance3D).mesh.get_faces()
	_unit_box.size=Vector3.ONE
	_unit_pipe.top_radius=1; _unit_pipe.bottom_radius=1; _unit_pipe.height=1
	_unit_pipe.radial_segments=20; _unit_pipe.rings=1
	for color in [Color("646d70"),Color("354950"),Color("655344"),Color("252d30")]:
		var mat := StandardMaterial3D.new()
		mat.albedo_color=color; mat.roughness=0.82; mat.metallic=0.4; mat.disable_fog=true
		_materials.append(mat)
	_materials[0].metallic=0
	_begin("EmbeddedRetainingCrown"); _crown(); _finish()
	_begin("PressureSpine"); _spine(); _finish()
	_begin("EasternTransferHall"); _hall(); _finish()
	_begin("NorthernRecess"); _north(); _finish()
	_begin("LowerDistributionWorks"); _lower(); _finish()
	_begin("ContinuousPenstocks"); _penstocks(); _finish()
	_faces.clear()

func _crown() -> void:
	_root.position.y=7.0
	# Two embedded abutments enclose a real service slot and carry the intake.
	for z in [221.0,245.0]: _box(Vector3(51,-15,z),Vector3(22,22,8),0)
	_box(Vector3(51,-6,233),Vector3(22,4,32),0)
	_box(Vector3(54,-25,233),Vector3(28,4,32),0)
	_box(Vector3(61,-15,233),Vector3(3,18,16),2)
	_fixture(Vector3(38,-9,233),false)
	_box(Vector3(27,-17,219),Vector3(48,7,32),0)

func _spine() -> void:
	_root.position=Vector3(-22,0,-14)
	# Deep back wall and continuous shear cheeks carry the crown to bedrock.
	_box(Vector3(53,-61,233),Vector3(14,92,34),0)
	for z in [212.0,254.0]: _box(Vector3(39,-62,z),Vector3(30,94,8),0)
	_box(Vector3(43,-105,233),Vector3(42,12,54),0)
	for depth in [28.0,48.0,72.0,91.0]:
		_box(Vector3(37,-depth,233),Vector3(26,2,38),0)
		_gallery(Vector3(23,-depth+1,216),Vector3(23,-depth+1,250),3.0)
		_box(Vector3(45.8,-depth+2.6,246),Vector3(0.25,3.2,1.7),3)
		_fixture(Vector3(30,-depth+6,247),false)
		_beam(Vector3(25,-depth-2,212),Vector3(45,-depth+8,212),2.4,2.8,0)
	for z in [249.0,250.0]: _pipe(Vector3(23,-10,z),Vector3(23,-100,z),0.16,3)
	for d in range(15,100,8): _beam(Vector3(22,-d,248.5),Vector3(25,-d,250.5),0.22,0.2,2)

func _hall() -> void:
	# Actual lateral excavation behind two monumental portal frames.
	_box(Vector3(106,-69,205),Vector3(78,6,66),0)
	for x in [81.0,119.0]:
		for z in [179.0,233.0]: _box(Vector3(x,-51,z),Vector3(8,36,9),0)
		_box(Vector3(x,-34,206),Vector3(8,6,63),0)
		_box(Vector3(x,-63,206),Vector3(11,6,63),0)
	for z in [188.0,222.0]:
		_box(Vector3(142,-50,z),Vector3(14,34,8),0)
		_beam(Vector3(121,-36,z),Vector3(145,-42,z),5,6,0)
	_gallery(Vector3(31,-47,233),Vector3(140,-47,233),4.0)
	for x in [80.0,119.0]: _beam(Vector3(x,-63,233),Vector3(x+9,-49,233),2.5,3.2,0)
	# The original R3 collar becomes a supported transfer beam over this hall.
	for angle in [0.9,1.2,1.5,1.8,2.0]:
		var at := _abyss.excavated_point(angle,49.0); var wall := _wall(angle,49.0)
		_beam(at,wall+_radial(angle),3.2,4.5,0)
		_beam(at+Vector3.DOWN*2,wall+Vector3.DOWN*12,2.2,3.2,0)
	_fixture(Vector3(80,-37,223),false)
	_fixture(Vector3(121,-39,196),true)
	sources.append(Vector3(118,-48,233))

func _north() -> void:
	for x in [-14.0,21.0]: _box(Vector3(x,-71,298),Vector3(9,20,22),0)
	_box(Vector3(3.5,-62,298),Vector3(44,5,22),0)
	_gallery(Vector3(17,-71,240),Vector3(21,-71,298),3.2)
	_beam(Vector3(21,-80,298),Vector3(17,-73,250),3.0,4.0,0)
	_fixture(Vector3(18,-65,292),true)
	sources.append(Vector3(21,-72,298))

func _lower() -> void:
	# Heavy anchored distribution region above the preserved basin.
	_box(Vector3(34,-104,219),Vector3(65,10,46),0)
	for z in [202.0,236.0]: _beam(Vector3(11,-88,z),Vector3(66,-100,z),5.0,6.0,0)
	for z in [212.0,226.0]:
		var wall := _outlet(z)
		_box(wall,Vector3(10,8,12),0)
		_box(wall-Vector3.RIGHT*3,Vector3(0.8,7,10),2)
	_gallery(Vector3(2,-90,202),Vector3(2,-90,236),3.2)
	_fixture(Vector3(16,-87,216),true)
	sources.append(Vector3(16,-96,219))

func _outlet(z: float) -> Vector3:
	# Actual horizontal penetration at the exact conduit elevation and Z.
	var start := Vector3(0,-96,z); var end := Vector3(180,-96,z)
	var best := end
	for i in range(0,_faces.size(),3):
		var hit: Variant=Geometry3D.segment_intersects_triangle(start,end,_faces[i],_faces[i+1],_faces[i+2])
		if hit!=null and hit.x<best.x: best=hit
	return best

func _penstocks() -> void:
	# Continuous sweeps: intake sleeves, descent, long-radius bends, bulkheads.
	for z in [212.0,226.0]:
		var points: Array[Vector3]=[Vector3(62,-15,z),Vector3(9,-15,z)]
		for i in range(1,13):
			var a := PI*0.5*i/12.0
			points.append(Vector3(9-6*sin(a),-21+6*cos(a),z))
		points.append(Vector3(3,-88,z))
		for i in range(1,13):
			var a := PI*0.5*i/12.0
			points.append(Vector3(10-7*cos(a),-88-7*sin(a),z))
		var wall := _outlet(z)
		points.append(wall+Vector3.RIGHT*2)
		_sweep(points,2.4)
		for d in [31.0,55.0,78.0]:
			_flange(Vector3(3,-d,z),Vector3.UP,2.4)
			_beam(Vector3(3,-d,z),Vector3(25,-d,z),1.2,1.5,2)
			_box(Vector3(23.5,-d,z),Vector3(1.5,5,6),2)
		_flange(points[0],Vector3.RIGHT,2.4)
		_flange(points[-1]-Vector3.RIGHT*4,(points[-1]-points[-2]).normalized(),2.4)
		connections.append({"source":points[0],"destination":points[-1],"path":points,"radius":2.4,"supports":"spine saddles at depths 31,55,78; crown and lower thrust blocks"})
		sources.append(Vector3(3,-55,z))

func _sweep(points: Array[Vector3],radius: float) -> void:
	var st := _surfaces[1]
	for i in points.size()-1:
		var ta := (points[mini(i+1,points.size()-1)]-points[maxi(0,i-1)]).normalized()
		var tb := (points[mini(i+2,points.size()-1)]-points[i]).normalized()
		var u := Vector3.FORWARD
		var va := ta.cross(u).normalized(); var vb := tb.cross(u).normalized()
		for j in 24:
			var a := TAU*j/24; var b := TAU*(j+1)/24
			var p := points[i]+(u*cos(a)+va*sin(a))*radius
			var q := points[i]+(u*cos(b)+va*sin(b))*radius
			var r := points[i+1]+(u*cos(a)+vb*sin(a))*radius
			var s := points[i+1]+(u*cos(b)+vb*sin(b))*radius
			for tri in [[p,r,q],[q,r,s]]:
				var normal: Vector3=(tri[1]-tri[0]).cross(tri[2]-tri[0]).normalized()
				for v in tri:
					st.set_normal(-normal); st.set_uv(Vector2(v.x,v.y)*0.1); st.add_vertex(v)

func _gallery(a: Vector3,b: Vector3,width: float) -> void:
	_beam(a-Vector3.UP,b-Vector3.UP,width,2,0)
	var side := (b-a).normalized().cross(Vector3.UP)*width*0.5
	for sign_side in [-1.0,1.0]:
		var p: Vector3=a+side*sign_side; var q: Vector3=b+side*sign_side
		for h in [0.55,1.1]: _beam(p+Vector3.UP*h,q+Vector3.UP*h,0.08,0.08,2)
		var count := int(ceil(a.distance_to(b)/3))
		for j in count+1:
			var at := p.lerp(q,float(j)/count)
			_beam(at,at+Vector3.UP*1.15,0.09,0.09,2)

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
		_root.add_child(node)

func _radial(a: float) -> Vector3: return Vector3(sin(a),0,-cos(a))

func _wall(a: float,d: float) -> Vector3:
	# Ray against actual rendered mesh, including localized mouth geometry.
	var start := ShoreAbyss.CENTER+Vector3.DOWN*d
	var end := start+_radial(a)*240.0
	var best := end
	for i in range(0,_faces.size(),3):
		var lo := minf(_faces[i].y,minf(_faces[i+1].y,_faces[i+2].y))
		var hi := maxf(_faces[i].y,maxf(_faces[i+1].y,_faces[i+2].y))
		if -d<lo-0.01 or -d>hi+0.01: continue
		var hit: Variant=Geometry3D.segment_intersects_triangle(start,end,_faces[i],_faces[i+1],_faces[i+2])
		if hit!=null and start.distance_squared_to(hit)<start.distance_squared_to(best): best=hit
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

func _fixture(at: Vector3,amber: bool) -> void:
	_box(at,Vector3(1.4,0.4,0.5),3)
	var glow := StandardMaterial3D.new(); glow.albedo_color=Color("bd915e") if amber else Color("8eafb5")
	glow.emission_enabled=true; glow.emission=glow.albedo_color; glow.emission_energy_multiplier=1.5
	var mesh := BoxMesh.new(); mesh.size=Vector3(0.9,0.16,0.3)
	var lamp := MeshInstance3D.new(); lamp.mesh=mesh; lamp.material_override=glow; lamp.position=at+Vector3.DOWN*0.22; _root.add_child(lamp)
	var light := OmniLight3D.new(); light.position=at+Vector3.DOWN; light.light_color=glow.albedo_color
	light.light_energy=2.2; light.omni_range=22; light.shadow_enabled=false; _root.add_child(light)
