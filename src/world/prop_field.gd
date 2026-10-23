class_name ShorePropField
extends Node3D

const ROAD_HALF_WIDTH := 4.25
const ROAD_END_Z := 142.0
const Z_MIN := -76.0
const FOLIAGE_SHADER_PATH := "res://shaders/environment/foliage.gdshader"
const PROP_SHADER_PATH := "res://shaders/environment/authored_prop.gdshader"
const NATURE_ROOT := "res://assets/models/environment/nature/"
const VEHICLE_ROOT := "res://assets/models/vehicles/psx/"
const UTILITY_POLE_ZS := [-56.0, -39.0, -22.0, -5.0, 12.0, 29.0, 46.0, 63.0, 80.0, 97.0, 114.0, 131.0]
const UTILITY_CONDUCTOR_OFFSETS := [-0.92, 0.0, 0.92]

var _road_curve: Callable
var ground: ShoreGroundSurface
var _rng := RandomNumberGenerator.new()
var _hazard_lights: Array[OmniLight3D] = []
var _hazard_timer := 0.0
var _hazard_lenses: Array[MeshInstance3D] = []
var _buoy: Node3D
var _buoy_light: OmniLight3D
var _buoy_timer := 0.0
var _foliage_materials: Array[ShaderMaterial] = []
var _prop_materials: Array[ShaderMaterial] = []


func build(road_curve: Callable) -> void:
	_road_curve = road_curve
	ground=(get_parent().get_node("Terrain") as ShoreTerrain).ground
	_rng.seed = 19081996
	name = "Props"
	_place_nature_batches()
	_place_roadside_objects()
	_place_vehicles()
	_build_power_lines()
	_place_maritime_buoy()
	_batch_infrastructure()
	var witness := preload("res://src/world/forest_witness.gd").new()
	add_child(witness)
	witness.build(_road_curve)

func _batch_infrastructure() -> void:
	# Preserve authored parts as hidden construction records; draw shared materials once.
	var groups: Dictionary = {}
	for node in get_children():
		if not node is MeshInstance3D or not node.material_override is ShaderMaterial: continue
		var material := node.material_override as ShaderMaterial
		if material.shader.resource_path != ShoreGeometry.SURFACE_SHADER_PATH: continue
		var key := str(material.get_shader_parameter("base_color"))+str(material.get_shader_parameter("accent_color"))
		if not groups.has(key): groups[key] = []
		groups[key].append(node)
	for key in groups:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for node in groups[key]:
			st.append_from(node.mesh,0,node.transform)
			node.visible = false
		ShoreGeometry.add_static_mesh(self,"InfrastructureBatch",st.commit(),groups[key][0].material_override,false)


func _process(delta: float) -> void:
	_hazard_timer += delta
	var hazards_on := fmod(_hazard_timer, 0.95) < 0.45
	for light in _hazard_lights:
		if is_instance_valid(light):
			light.light_energy = 1.8 if hazards_on else 0.0
	for lens in _hazard_lenses:
		lens.visible = hazards_on
	_buoy_timer += delta
	if _buoy != null and is_instance_valid(_buoy):
		var ocean := get_parent().get_node("Ocean") as ShoreOcean
		_buoy.position.y = ocean.surface_height(_buoy.position)+0.32
		_buoy.rotation.z = sin(_buoy_timer * 0.85) * 0.08
		_buoy.rotation.x = cos(_buoy_timer * 0.72) * 0.06
	if _buoy_light != null and is_instance_valid(_buoy_light):
		_buoy_light.light_energy = 0.55 + 0.08*sin(_buoy_timer*0.7)


func update_weather(wind_strength: float, wind_direction: Vector2) -> void:
	for material in _foliage_materials:
		material.set_shader_parameter("wind_strength", wind_strength)
		material.set_shader_parameter("wind_direction", wind_direction)


func update_chasm_influence(influence: float) -> void:
	for material in _prop_materials:
		material.set_shader_parameter("abyss_influence", clampf(influence, 0.0, 1.0))


func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	# Trees keep their proportions; the moving landmark carries the impossible motion.
	pass


func _road_center(z: float) -> float:
	return float(_road_curve.call(z))


func _place_nature_batches() -> void:
	# One wind-shaped conifer family follows the geological ridges.
	# Rocks are part of the terrain heightfield, never scattered imported blobs.
	var groups: Dictionary = {}
	var occupied: Array[Vector2] = []
	for cluster in 48:
		var center := Vector2(_rng.randf_range(8.0,23.0) if cluster<14 else _rng.randf_range(12.0,105.0),_rng.randf_range(-65.0,128.0))
		for i in 30:
			var offset := center.x+_rng.randfn(0.0,9.0)
			var z := center.y+_rng.randfn(0.0,12.0)
			if offset<7.5 or z < -71 or z > 135: continue
			var point := Vector2(offset,z)
			var crowded := false
			for existing in occupied:
				if point.distance_squared_to(existing)<3.5:
					crowded = true
					break
			if crowded: continue
			var y := ground.height(_road_center(z)+offset,z)
			var slope := absf(ShoreGeometry.coast_height(offset+1.0,z)-ShoreGeometry.coast_height(offset-1.0,z))*0.5
			if slope > 2.8: continue
			occupied.append(point)
			var size := _rng.randf_range(0.65,1.75)
			if i%9 == 0: size *= 1.4
			_append_transform(groups,NATURE_ROOT+"Pine_2.gltf",Vector3(_road_center(z)+offset,y-0.18,z),Vector3(size*0.86,size*1.15,size*0.86),_rng.randf()*TAU)
	for i in 240:
		var z := _rng.randf_range(-70,136)
		var offset := _rng.randf_range(5.1,13.0) if i%3 != 0 else _rng.randf_range(-10.0,-6.0)
		if absf(z-28.0)<8 and offset<0: continue
		var size := _rng.randf_range(0.5,1.2)
		_append_transform(groups,NATURE_ROOT+"Grass_Wispy_Tall.gltf",Vector3(_road_center(z)+offset,ground.height(_road_center(z)+offset,z)-0.08,z),Vector3(size,size*0.8,size),_rng.randf()*TAU)
	for path in groups:
		_create_multimesh_group(String(path), groups[path] as Array, true)


func _append_transform(groups: Dictionary, path: String, position: Vector3, scale_value: Vector3, yaw: float) -> void:
	if not groups.has(path):
		groups[path] = []
	var transforms: Array = groups[path]
	if "nature/" in path and ShoreExperience.on_hill_path(position.x-_road_center(position.z),position.z): return
	# Local maintenance clearance around the relocated R5-A turnaround. Keep the
	# deterministic forest outside this small corridor unchanged, including RNG.
	if "Pine" in path and position.z>83 and position.z<104:
		var p:=Vector2(position.x,position.z)
		var a:=Vector2(_road_center(84)+10.5,84)
		var turn:=Vector2(_road_center(94)+17.0,98)
		var c:=Vector2(_road_center(84)+20.5,84)
		var clearance:=2.7+scale_value.x*1.5
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,a,turn-Vector2(1.7,0)))<clearance or p.distance_to(Geometry2D.get_closest_point_to_segment(p,turn+Vector2(1.7,0),c))<clearance:return
	transforms.append(Transform3D(Basis(Vector3.UP, yaw).scaled(scale_value), position))
	groups[path] = transforms


func _create_multimesh_group(path: String, transforms: Array, foliage: bool) -> void:
	var source_mesh := ShoreResourceCatalog.get_mesh(path)
	if source_mesh == null:
		return
	var mesh := source_mesh.duplicate() as ArrayMesh
	if mesh == null:
		push_error("Expected imported ArrayMesh: " + path)
		return
	for surface_index in mesh.get_surface_count():
		var source_material := source_mesh.surface_get_material(surface_index)
		if foliage:
			mesh.surface_set_material(surface_index, _make_foliage_material(source_material, surface_index, path))
		else:
			# Rocks use the same authored iron/slate treatment as the vehicles and
			# maritime remnants instead of retaining a bright, unrelated import
			# material. This is the final palette handoff for every roadside asset.
			mesh.surface_set_material(surface_index, _make_prop_material(source_material, path))
	var cells: Dictionary = {}
	for transform in transforms:
		var at: Vector3 = transform.origin
		var cell := Vector2i(floori(at.x/32.0),floori(at.z/32.0))
		if not cells.has(cell): cells[cell] = []
		cells[cell].append(transform)
	for cell in cells:
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.instance_count = cells[cell].size()
		multimesh.mesh = mesh
		for index in cells[cell].size():
			multimesh.set_instance_transform(index,cells[cell][index])
		var instance := MultiMeshInstance3D.new()
		instance.name = "NatureBatch_" + path.get_file().get_basename()
		instance.multimesh = multimesh
		instance.extra_cull_margin=0.25
		instance.lod_bias=2.0
		add_child(instance,true)


func _make_foliage_material(source: Material, surface_index: int, path: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(FOLIAGE_SHADER_PATH) as Shader
	var tint := Color(0.42, 0.52, 0.56, 1.0)
	if source is StandardMaterial3D:
		var standard := source as StandardMaterial3D
		if standard.albedo_texture != null:
			material.set_shader_parameter("albedo_texture", standard.albedo_texture)
		tint = standard.albedo_color * Color(0.50, 0.62, 0.69, 1.0)
	material.set_shader_parameter("tint", tint)
	material.set_shader_parameter("sway_scale", 1.15 if surface_index > 0 else 0.58)
	material.set_shader_parameter("plant_height",1.2 if "Grass_" in path else 8.0)
	material.set_shader_parameter("watch_scale", 0.26 if "Grass_" in path else 1.0)
	material.set_shader_parameter("gothic_stretch", 1.0)
	_foliage_materials.append(material)
	return material


func _place_roadside_objects() -> void:
	for z_value in UTILITY_POLE_ZS:
		var z := float(z_value)
		_build_utility_pole(z)
	_build_road_omen(-34.0, -3.4, false)
	_build_road_omen(31.0, 3.4, true)
	# Keep the route visually open. The former full-width gate frames (and their
	# colliders) were the “road blocker” that made the street feel impassable.
	_build_road_spike(65.0, -1.5, "RoadSpikeA")
	_build_road_spike(67.0, 1.4, "RoadSpikeB")
	var streetlights := [[-14.0, 0.82, Color("d5a36f")], [43.0, 0.68, Color("8ca7b2")], [94.0, 0.56, Color("829ca8")], [128.0, 0.38, Color("617984")]]
	for spec in streetlights:
		var z: float = spec[0]
		_build_crooked_streetlight(z, spec[2] as Color)
		_add_road_light(z, float(spec[1]), spec[2] as Color)


func _place_vehicles() -> void:
	var sedan_pos := Vector3(_road_center(-14.0) - 2.75, 0.06, -14.0)
	var sedan := _place_model(VEHICLE_ROOT + "sedan/Car2.obj", sedan_pos, Vector3.ONE * 0.72, -0.18, Vector3(2.45, 1.75, 5.2))
	if sedan != null: sedan.name = "BreakdownSedan"
	_build_road_spike(-19.0, -2.6, "BreakdownRoadSpike")
	_vehicle_indicators(sedan,1.10,0.89,-3.23,3.18)
	var wagon_pos := Vector3(_road_center(58.0) + 2.15, 0.06, 58.0)
	var wagon := _place_model(VEHICLE_ROOT + "wagon/Car.obj", wagon_pos, Vector3.ONE * 0.70, PI - 0.22, Vector3(2.4, 1.8, 5.1))
	if wagon != null: wagon.name = "AbandonedWagon"
	_vehicle_indicators(wagon,1.03,0.91,-3.02,3.01)
	var headlight := OmniLight3D.new()
	headlight.name = "DimHeadlight"
	headlight.light_color = Color("dbe6e8")
	headlight.light_energy = 0.85
	headlight.omni_range = 7.0
	headlight.position = _vehicle_surface(wagon,Vector3(0.78,0.92,3.01))
	wagon.add_child(headlight)
	var burned_pos := Vector3(_road_center(24.0) - 2.9, 0.06, 24.0)
	var burned := _place_model(VEHICLE_ROOT + "burned/Car6.obj", burned_pos, Vector3.ONE * 0.72, 0.14, Vector3(2.3, 1.65, 4.8))
	if burned != null: burned.name = "BurnedOverlookCar"


func _vehicle_indicators(vehicle: Node3D,width: float,height: float,front: float,rear: float) -> void:
	if vehicle == null: return
	for end in [front,rear]:
		for side in [-1.0,1.0]:
			_add_hazard_light(vehicle,Vector3(side*width,height,end))


func _add_hazard_light(vehicle: Node3D,at: Vector3) -> void:
	at=_vehicle_surface(vehicle,at)
	var light := OmniLight3D.new()
	light.name = "HazardLight"
	light.light_color = Color("ff9822")
	light.light_energy = 1.8
	light.omni_range = 4.8
	light.position = at
	vehicle.add_child(light)
	_hazard_lights.append(light)
	var lens := BoxMesh.new()
	lens.size = Vector3(0.23,0.12,0.045)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ffbc52")
	var surface := MeshInstance3D.new()
	surface.name = "BlinkingIndicatorLens"
	surface.mesh = lens
	surface.material_override = material
	surface.position = at
	vehicle.add_child(surface)
	_hazard_lenses.append(surface)

func _vehicle_surface(vehicle: Node3D,at: Vector3) -> Vector3:
	# Project onto the actual body rather than merely testing its bounding box.
	var mesh := (vehicle as MeshInstance3D).mesh
	var faces := mesh.get_faces()
	var start := Vector3(at.x,at.y,signf(at.z)*12.0)
	var direction := Vector3(0,0,-signf(at.z))
	var nearest := 100.0
	var result := at
	for i in range(0,faces.size(),3):
		var hit: Variant = Geometry3D.ray_intersects_triangle(start,direction,faces[i],faces[i+1],faces[i+2])
		if hit != null and start.distance_to(hit)<nearest:
			nearest=start.distance_to(hit)
			result=hit-direction*0.018
	return result


func _build_power_lines() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for conductor_value in UTILITY_CONDUCTOR_OFFSETS:
		var conductor := float(conductor_value)
		for i in UTILITY_POLE_ZS.size() - 1:
			var z0: float = UTILITY_POLE_ZS[i]
			var z1: float = UTILITY_POLE_ZS[i + 1]
			var p0 := _utility_wire_anchor(z0, conductor)
			var p1 := _utility_wire_anchor(z1, conductor)
			var lateral := Vector3(-(p1.z - p0.z), 0.0, p1.x - p0.x).normalized() * 0.027
			for step in 8:
				var t0 := float(step) / 8.0
				var t1 := float(step + 1) / 8.0
				var a := p0.lerp(p1, t0); a.y -= sin(t0 * PI) * 0.62
				var b := p0.lerp(p1, t1); b.y -= sin(t1 * PI) * 0.62
				ShoreGeometry.add_triangle(st, a - lateral, b - lateral, a + lateral)
				ShoreGeometry.add_triangle(st, a + lateral, b - lateral, b + lateral)
	st.generate_normals()
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.28, 0.36, 0.38, 0.90)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	ShoreGeometry.add_static_mesh(self, "PowerLines", st.commit(), material, false)


func _utility_pole_top(z: float) -> Vector3:
	var crook := sin(z * 0.117) * 0.22 - smoothstep(54.0, ROAD_END_Z, z) * 0.34
	return Vector3(_road_center(z) + 6.1 + crook, 7.15, z)


func _utility_wire_anchor(z: float, conductor: float) -> Vector3:
	var top := _utility_pole_top(z)
	return top + Vector3(conductor, 0.23 - absf(conductor) * 0.09, 0.0)


func _build_utility_pole(z: float) -> void:
	var dark_wood := ShoreGeometry.make_ps1_material(Color("171b1b"), Color("080b0c"), 0.34, 0.05, 0.7)
	var dead_metal := ShoreGeometry.make_ps1_material(Color("1b2628"), Color("070d0f"), 0.20, 0.04, 0.9)
	var glass := ShoreGeometry.make_ps1_material(Color("40565a"), Color("101c1f"), 0.18, 0.02, 0.8)
	var base := Vector3(_road_center(z) + 6.1, 0.0, z)
	var knee := base + Vector3(sin(z * 0.117) * 0.09, 4.35, 0.04)
	var top := _utility_pole_top(z)
	_add_cylinder_between("UtilityPoleStem", base, knee, 0.105, dark_wood, 7)
	_add_cylinder_between("UtilityPoleCrookedCrown", knee, top, 0.086, dark_wood, 7)
	var cross_left := top + Vector3(-1.34, 0.0, 0.0)
	var cross_right := top + Vector3(1.34, 0.0, 0.0)
	_add_cylinder_between("UtilityCrossarm", cross_left, cross_right, 0.075, dead_metal, 6)
	for conductor_index in UTILITY_CONDUCTOR_OFFSETS.size():
		var anchor := _utility_wire_anchor(z, float(UTILITY_CONDUCTOR_OFFSETS[conductor_index]))
		_add_cylinder_between("PorcelainInsulator_%d_%d" % [int(z + 100.0), conductor_index], anchor - Vector3(0.0, 0.23, 0.0), anchor, 0.065, glass, 7)
	ShoreGeometry.add_box_collider(self, "UtilityPoleCollider", base + Vector3(0.0, 3.4, 0.0), Vector3(0.32, 6.8, 0.32))


func _build_crooked_streetlight(z: float, _lamp_color: Color) -> void:
	var material := ShoreGeometry.make_ps1_material(Color("182123"), Color("070b0c"), 0.22, 0.04, 0.85)
	var base := Vector3(_road_center(z) - 5.4, 0.0, z)
	var p1 := base + Vector3(-0.08, 2.45, 0.0)
	var p2 := base + Vector3(0.22, 4.35, 0.02)
	var p3 := base + Vector3(0.72, 5.35, 0.04)
	var lamp := base + Vector3(1.38, 5.42, 0.04)
	_add_cylinder_between("CrookedLampLower", base, p1, 0.078, material, 7)
	_add_cylinder_between("CrookedLampMiddle", p1, p2, 0.068, material, 7)
	_add_cylinder_between("CrookedLampHook", p2, p3, 0.058, material, 7)
	_add_cylinder_between("CrookedLampHead", p3, lamp, 0.052, material, 7)
	var shade := SphereMesh.new()
	shade.radius = 0.22
	shade.height = 0.34
	shade.radial_segments = 8
	shade.rings = 4
	_add_primitive("CrookedLampShade", shade, lamp + Vector3(0.0, -0.12, 0.0), material)
	var bulb := SphereMesh.new()
	bulb.radius = 0.16
	bulb.height = 0.20
	bulb.radial_segments = 8
	bulb.rings = 4
	var emissive := StandardMaterial3D.new()
	emissive.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	emissive.albedo_color = _lamp_color
	_add_primitive("StreetlampBulb",bulb,lamp+Vector3.DOWN*0.26,emissive)


func _build_road_omen(z: float, lateral_offset: float, mirrored: bool) -> void:
	var material := ShoreGeometry.make_ps1_material(Color("22292a"), Color("090e10"), 0.24, 0.06, 0.76)
	var base := Vector3(_road_center(z) + lateral_offset, 0.0, z)
	var top := base + Vector3(0.18 if mirrored else -0.18, 3.15, 0.0)
	_add_cylinder_between("BentOmenPost", base, top, 0.075, material, 7)
	var sign_mesh := BoxMesh.new()
	sign_mesh.size = Vector3(1.28, 1.62, 0.10)
	var sign := _add_primitive("BlankRoadOmen", sign_mesh, top + Vector3(0.0, -0.32, 0.0), material)
	sign.rotation.z = -0.14 if mirrored else 0.14


func _build_road_spike(z: float, lateral_offset: float, node_name: String) -> void:
	var material := ShoreGeometry.make_ps1_material(Color("263033"), Color("090e10"), 0.20, 0.06, 0.78)
	var spike := CylinderMesh.new()
	spike.bottom_radius = 0.23
	spike.top_radius = 0.015
	spike.height = 1.35
	spike.radial_segments = 6
	var instance := _add_primitive(node_name, spike, Vector3(_road_center(z) + lateral_offset, 0.675, z), material)
	instance.rotation.z = sin(z * 0.21) * 0.16


func _add_cylinder_between(node_name: String, start: Vector3, finish: Vector3, radius: float, material: Material, sides: int, parent: Node3D = null) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.86
	mesh.bottom_radius = radius
	mesh.height = start.distance_to(finish)
	mesh.radial_segments = sides
	var actual_parent := self if parent == null else parent
	var instance := _add_primitive(node_name, mesh, start.lerp(finish, 0.5), material, actual_parent)
	instance.quaternion = Quaternion(Vector3.UP, (finish - start).normalized())
	return instance


func _add_primitive(node_name: String, mesh: PrimitiveMesh, position: Vector3, material: Material, parent: Node3D = null) -> MeshInstance3D:
	var actual_parent := self if parent == null else parent
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.material_override = material
	instance.position = position if actual_parent == self else actual_parent.to_local(position)
	actual_parent.add_child(instance)
	return instance


func _place_maritime_buoy() -> void:
	_buoy = _place_model("res://assets/models/props/maritime/maritime-buoy.glb", Vector3(-78.0, -3.4, -60.0), Vector3.ONE * 3.0, 0.0, null)
	if _buoy != null:
		_buoy.name = "MaritimeBuoy"
		var finish := ShaderMaterial.new()
		finish.shader=load("res://shaders/environment/buoy.gdshader")
		for mesh in _buoy.find_children("*","MeshInstance3D",true,false):
			mesh.material_override=finish
		var lens := SphereMesh.new()
		lens.radius=0.14; lens.height=0.28; lens.radial_segments=12; lens.rings=6
		var emissive := StandardMaterial3D.new()
		emissive.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		emissive.albedo_color=Color("e0a049")
		var beacon := ShoreGeometry.add_static_mesh(_buoy,"BeaconLens",lens,emissive,false)
		beacon.position=Vector3(0,3.2,0)
		var halo := QuadMesh.new()
		halo.size=Vector2(4.5,4.5)
		var glow := ShaderMaterial.new()
		glow.shader=load("res://shaders/effects/signal_glow.gdshader")
		glow.set_shader_parameter("glow_color",Vector3(1.0,0.5,0.1))
		glow.set_shader_parameter("distance_extinction",0.018)
		glow.set_shader_parameter("strength",0.22)
		ShoreGeometry.add_static_mesh(beacon,"BeaconHalo",halo,glow,false)
		_buoy_light = OmniLight3D.new()
		_buoy_light.name = "BuoyBeaconLight"
		_buoy_light.light_color = Color("ffaa33")
		_buoy_light.light_energy = 0.55
		_buoy_light.omni_range = 14.0
		_buoy_light.position = Vector3(0.0, 3.2, 0.0)
		_buoy.add_child(_buoy_light)


func _add_road_light(z: float, energy: float, color: Color) -> void:
	var light := OmniLight3D.new()
	light.name = "Streetlight_%03d" % int(z + 100.0)
	light.light_color = color
	light.light_energy = energy * 9.0
	light.omni_range = 13.0
	light.omni_attenuation = 1.35
	light.shadow_enabled = false
	light.position = Vector3(_road_center(z) - 4.55, 4.55, z)
	add_child(light)


func _place_model(path: String, position: Vector3, scale_value: Vector3, yaw: float, collider_size: Variant) -> Node3D:
	var instance := ShoreResourceCatalog.instantiate_model(path)
	if instance == null:
		return null
	instance.position = position
	instance.scale = scale_value
	instance.rotation.y = yaw
	_apply_cohesive_style(instance, path)
	add_child(instance)
	if collider_size is Vector3:
		var body := StaticBody3D.new()
		body.name = instance.name + "Collider"
		if "vehicles/" in path: body.set_meta("footstep_surface","metal")
		var shape := BoxShape3D.new()
		shape.size = collider_size as Vector3
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position.y = (collider_size as Vector3).y * 0.5
		body.add_child(collider)
		instance.add_child(body)
	return instance


func _apply_cohesive_style(instance: Node3D, path: String) -> void:
	var meshes: Array[MeshInstance3D] = []
	if instance is MeshInstance3D:
		meshes.append(instance as MeshInstance3D)
	for child in instance.find_children("*", "MeshInstance3D", true, false):
		meshes.append(child as MeshInstance3D)
	for mesh_instance in meshes:
		if mesh_instance.mesh == null:
			continue
		for surface_index in mesh_instance.mesh.get_surface_count():
			var source := mesh_instance.mesh.surface_get_material(surface_index)
			mesh_instance.set_surface_override_material(surface_index, _make_prop_material(source, path))


func _make_prop_material(source: Material, path: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(PROP_SHADER_PATH) as Shader
	var tint := Color.WHITE
	if "vehicles/" in path:
		tint = Color(0.56, 0.63, 0.65, 1.0)
		material.set_shader_parameter("style_strength", 0.78)
	elif "maritime" in path:
		tint = Color(0.48, 0.59, 0.62, 1.0)
		material.set_shader_parameter("style_strength", 0.76)
	else:
		tint = Color(0.58, 0.66, 0.65, 1.0)
		material.set_shader_parameter("style_strength", 0.82)
	if source is StandardMaterial3D:
		var standard := source as StandardMaterial3D
		tint *= standard.albedo_color
		if standard.albedo_texture != null:
			material.set_shader_parameter("albedo_texture", standard.albedo_texture)
			material.set_shader_parameter("use_albedo_texture", true)
	material.set_shader_parameter("source_tint", tint)
	_prop_materials.append(material)
	return material
