extends Node3D

## A small working launch: shaped double hull, transom, thwart seats, outboard,
## rub rail and faded registration. Local origin is the loaded waterline.
const SECTIONS := [Vector2(-3.0,0.04),Vector2(-2.55,0.62),Vector2(-1.4,1.08),Vector2(0.6,1.13),Vector2(2.35,0.92)]
var _ocean: ShoreOcean
var _anchor := Vector3(-74,0,54)
var _yaw := -0.48

func build(ocean: ShoreOcean) -> void:
	name = "MorrowMotorLaunch"
	_ocean = ocean
	var hull := _paint(Color("a8b5ad"),true)
	var inside := _paint(Color("375b60"),false)
	var wood := _paint(Color("6e6552"),false)
	var metal := _paint(Color("252e35"),false)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SECTIONS.size()-1:
		for side in [-1.0,1.0]:
			var a := _profile(SECTIONS[i],side)
			var b := _profile(SECTIONS[i+1],side)
			for k in 2: _quad(st,a[k],b[k],a[k+1],b[k+1])
	var stern := _profile(SECTIONS[-1],1.0)
	var port := _profile(SECTIONS[-1],-1.0)
	for k in 2: _quad(st,stern[k],port[k],stern[k+1],port[k+1])
	st.generate_normals()
	var hull_mesh := st.commit()
	ShoreGeometry.add_static_mesh(self,"ShapedHull",hull_mesh,hull,false)
	var body := AnimatableBody3D.new()
	body.name = "BoatHullCollision"
	body.set_meta("footstep_surface","wood")
	body.sync_to_physics = false
	var collider := CollisionShape3D.new()
	collider.shape = hull_mesh.create_convex_shape()
	body.add_child(collider)
	add_child(body)
	var inner := SurfaceTool.new()
	inner.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in SECTIONS.size()-1:
		var a: Vector2 = SECTIONS[i]
		var b: Vector2 = SECTIONS[i+1]
		_quad(inner,Vector3(-a.y*0.67,-0.06,a.x),Vector3(a.y*0.67,-0.06,a.x),Vector3(-b.y*0.67,-0.06,b.x),Vector3(b.y*0.67,-0.06,b.x))
		for side in [-1.0,1.0]:
			_quad(inner,Vector3(a.y*0.67*side,-0.06,a.x),Vector3(b.y*0.67*side,-0.06,b.x),Vector3((a.y-0.045)*side,0.49,a.x),Vector3((b.y-0.045)*side,0.49,b.x))
			_tube("RubRail",Vector3(a.y*side,0.51,a.x),Vector3(b.y*side,0.51,b.x),0.047,metal)
	inner.generate_normals()
	ShoreGeometry.add_static_mesh(self,"PaintedCockpit",inner.commit(),inside,false)
	for z in [-1.25,0.25,1.65]:
		_box("WeatheredThwart",Vector3(0,0.25,z),Vector3(1.65,0.12,0.33),wood)
		for x in [-0.58,0.58]: _box("SeatBracket",Vector3(x,0.07,z),Vector3(0.065,0.34,0.21),metal)
	for z in [-1.8,-0.8,0.4,1.4]:
		_box("FloorRib",Vector3(0,-0.015,z),Vector3(1.2,0.08,0.045),inside)
	_box("OutboardCowling",Vector3(0,0.50,2.62),Vector3(0.48,0.64,0.55),metal)
	_box("EngineStripe",Vector3(0,0.63,2.905),Vector3(0.40,0.08,0.014),hull)
	_box("OutboardLeg",Vector3(0,-0.26,2.68),Vector3(0.15,0.95,0.20),metal)
	_box("CavitationPlate",Vector3(0,-0.56,2.7),Vector3(0.48,0.035,0.36),metal)
	_tube("Tiller",Vector3(0.17,0.47,2.5),Vector3(0.43,0.49,1.7),0.032,metal)
	for x in [-0.8,0.8]:
		_tube("SternGrab",Vector3(x,0.51,1.85),Vector3(x,0.65,2.14),0.025,metal)
	for side in [-1.0,1.0]:
		var label := Label3D.new()
		label.name = "FadedRegistration"
		label.text = "MORROW  07"
		label.font_size = 48
		label.pixel_size = 0.0026
		label.modulate = Color("c9c0a4")
		label.outline_size = 0
		label.position = Vector3(side*1.115,0.36,-0.3)
		label.rotation.y = side*PI*0.5
		add_child(label)
	# A mooring eye and chain descend from the bow into the sea.
	for i in 7:
		var ring := TorusMesh.new()
		ring.inner_radius=0.035; ring.outer_radius=0.058; ring.rings=8; ring.ring_segments=4
		var link := ShoreGeometry.add_static_mesh(self,"AnchorChain",ring,metal,false)
		link.position=Vector3(0,0.37-float(i)*0.10,-3.02-float(i)*0.024)
		link.rotation=Vector3(PI*0.5,0,PI*0.5 if i%2==0 else 0.0)
	var passenger := preload("res://src/world/boat_passenger.gd").new()
	add_child(passenger)
	passenger.build()
	var lamp := OmniLight3D.new()
	lamp.name="CabinOilLamp"
	lamp.position=Vector3(0.68,1.0,-0.35)
	lamp.light_color=Color("caab80")
	lamp.light_energy=0.8
	lamp.omni_range=10.0
	lamp.shadow_enabled=true
	add_child(lamp)
	var glow := StandardMaterial3D.new()
	glow.albedo_color=Color("e5ab69")
	glow.emission_enabled=true
	glow.emission=Color("ffb955")
	glow.emission_energy_multiplier=2.0
	_box("OilLampGlass",lamp.position,Vector3(0.12,0.20,0.12),glow)
	for y in [-0.14,0.14]: _box("OilLampCap",lamp.position+Vector3.UP*y,Vector3(0.18,0.055,0.18),metal)
	_physics_process(0.0)

func _physics_process(_delta: float) -> void:
	if _ocean == null: return
	var forward := Vector3(sin(_yaw),0,cos(_yaw))
	var across := Vector3(cos(_yaw),0,-sin(_yaw))
	var bow := _ocean.surface_height(_anchor-forward*2.3)
	var stern := _ocean.surface_height(_anchor+forward*2.3)
	var port := _ocean.surface_height(_anchor-across*0.9)
	var starboard := _ocean.surface_height(_anchor+across*0.9)
	position=Vector3(_anchor.x,(bow+stern+port+starboard)*0.25,_anchor.z)
	rotation=Vector3(-atan2(stern-bow,4.6),_yaw,atan2(starboard-port,1.8))

func _profile(section: Vector2,side: float) -> Array[Vector3]:
	return [Vector3(section.y*0.24*side,-0.53,section.x),Vector3(section.y*0.78*side,-0.22,section.x),Vector3(section.y*side,0.50,section.x)]

func _paint(color: Color,stripe: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader=ShoreResourceCatalog.get_resource("res://shaders/environment/boat.gdshader") as Shader
	mat.set_shader_parameter("paint_color",Vector3(color.r,color.g,color.b))
	mat.set_shader_parameter("hull_stripe",stripe)
	mat.set_shader_parameter("wear_texture",ShoreResourceCatalog.get_resource("res://assets/textures/environment/boat_wear.png"))
	return mat

func _box(label: String,at: Vector3,size: Vector3,material: Material) -> void:
	var mesh := BoxMesh.new(); mesh.size=size
	var part := ShoreGeometry.add_static_mesh(self,label,mesh,material,false)
	part.position=at

func _tube(label: String,a: Vector3,b: Vector3,radius: float,material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius=radius; mesh.bottom_radius=radius; mesh.height=a.distance_to(b); mesh.radial_segments=6
	var part := ShoreGeometry.add_static_mesh(self,label,mesh,material,false)
	part.position=(a+b)*0.5
	part.basis=Basis(Quaternion(Vector3.UP,(b-a).normalized()))

func _quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	ShoreGeometry.add_triangle(st,a,b,c)
	ShoreGeometry.add_triangle(st,b,d,c)
