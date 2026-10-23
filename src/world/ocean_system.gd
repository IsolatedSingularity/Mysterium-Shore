class_name ShoreOcean
extends Node3D

const WATER_SHADER_PATH := "res://shaders/environment/water.gdshader"
const FOAM_TEXTURE_PATH := "res://assets/textures/environment/water/water_foam.png"

var _road_curve: Callable
var _water_material: ShaderMaterial
var _clock := 0.0
var _wind := 0.65
var _boat: Node3D
var _shore_material: ShaderMaterial
var _surf_contacts: Node3D
var signals: Dictionary = {}


func build(road_curve: Callable) -> void:
	_road_curve = road_curve
	name = "Ocean"
	_build_ocean()
	_build_lure()
	_build_wreck()
	var shore := get_parent().get_node("Terrain/ShingleShore") as MeshInstance3D
	_shore_material=shore.material_override as ShaderMaterial
	_shore_material.set_shader_parameter("waves",PackedVector4Array(ShoreSeaState.WAVES))
	_surf_contacts=preload("res://src/world/coastal_contacts.gd").new()
	add_child(_surf_contacts)
	_surf_contacts.configure(self)
	_boat = preload("res://src/world/motor_launch.gd").new()
	add_child(_boat)
	_boat.build(self)
	_build_signal("amber", "Fresnel lens fragment", _boat, Vector3(0.68,0.63,-0.7), Color("ffb44f"))
	# Foam is evaluated on the swell surface, so it cannot float above the water.


func update_weather(wind_strength: float, wind_direction: Vector2, rain_intensity: float) -> void:
	_wind = wind_strength
	if _water_material != null:
		_water_material.set_shader_parameter("wind_strength", wind_strength)
		_water_material.set_shader_parameter("wind_direction", wind_direction)
		_water_material.set_shader_parameter("storm_factor", rain_intensity)


func _build_ocean() -> void:
	var water := MeshInstance3D.new()
	water.name = "ColdSea"
	water.extra_cull_margin = 4.0
	water.mesh = _make_ocean_mesh()

	_water_material = ShaderMaterial.new()
	_water_material.shader = ShoreResourceCatalog.get_resource(WATER_SHADER_PATH) as Shader
	_water_material.set_shader_parameter("deep_color", Vector3(0.006, 0.026, 0.046))
	_water_material.set_shader_parameter("mid_color", Vector3(0.028, 0.102, 0.142))
	_water_material.set_shader_parameter("foam_tint", Vector3(0.72, 0.84, 0.87))
	_water_material.set_shader_parameter("foam_texture", ShoreResourceCatalog.get_resource(FOAM_TEXTURE_PATH))
	_water_material.set_shader_parameter("waves",PackedVector4Array(ShoreSeaState.WAVES))
	preload("res://src/world/water_interface.gd").attach(_water_material)
	water.material_override = _water_material
	add_child(water)


func _make_ocean_mesh() -> ArrayMesh:
	# Finite water ends inside opaque fog. The distant landmark is independent.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := 112
	var rows := 112
	for row in rows:
		var v0 := float(row) / rows
		var v1 := float(row + 1) / rows
		for column in columns:
			# Concentrate vertices across the playable shore and boat approach.
			var x0 := -10.0 - pow(float(column) / columns, 3.0) * 610.0
			var x1 := -10.0 - pow(float(column + 1) / columns, 3.0) * 610.0
			var a := Vector3(x0, -3.72, _ocean_z(v0))
			var b := Vector3(x1, -3.72, _ocean_z(v0))
			var c := Vector3(x0, -3.72, _ocean_z(v1))
			var d := Vector3(x1, -3.72, _ocean_z(v1))
			ShoreGeometry.add_triangle(st, a, c, b)
			ShoreGeometry.add_triangle(st, b, c, d)
	st.generate_normals()
	return st.commit()

func _ocean_z(v: float) -> float:
	var signed_v := v*2.0-1.0
	return 60.0+signf(signed_v)*pow(absf(signed_v),3.0)*620.0


func _build_lure() -> void:
	# A half-drowned iron cage gives the phosphorescent patch a focal object.
	var cage := MeshInstance3D.new()
	cage.name = "DrownedSignal"
	var ring := TorusMesh.new()
	ring.inner_radius = 0.52
	ring.outer_radius = 0.63
	ring.rings = 16
	ring.ring_segments = 6
	cage.mesh = ring
	cage.position = Vector3(-26,-3.54,28)
	cage.rotation_degrees = Vector3(62,12,18)
	cage.material_override = ShoreGeometry.make_ps1_material(Color("18332f"),Color("091e1c"),1.0,0.0,0.65)
	add_child(cage)
	cage.visible=false # The shore discovery now owns its anatomical silhouette.

	_build_signal("green", "Corroded anchor", self, Vector3(-26,-3.40,28), Color("54f4ac"))


func _physics_process(delta: float) -> void:
	_clock += delta
	if _shore_material != null:
		_shore_material.set_shader_parameter("sea_clock",_clock)
		_shore_material.set_shader_parameter("wind_strength",_wind)
	if _water_material != null:
		_water_material.set_shader_parameter("sea_clock",_clock)
		preload("res://src/world/water_interface.gd").sync(_water_material,["sea_clock","wind_strength","wind_direction","storm_factor","lure_active"])
	if signals.has("green") and not signals.green.collected:
		var signal_node := signals.green.node as Node3D
		signal_node.position.y=surface_height(signal_node.position)+0.18
		var cage := get_node("DrownedSignal") as Node3D
		cage.position.y=signal_node.position.y-0.12


func surface_height(at: Vector3) -> float:
	return ShoreSeaState.height(at,_clock,_wind)


func contains_water(at: Vector3) -> bool:
	return ShoreSeaState.contains(at)


func _build_signal(id: String,label: String,parent: Node3D,at: Vector3,color: Color) -> void:
	var item := Node3D.new()
	item.name=id.capitalize()+"Signal"
	parent.add_child(item)
	item.position=at
	preload("res://src/world/maritime_relics.gd").build(item,id)
	var halo := QuadMesh.new()
	halo.size=Vector2(1.35,1.35)
	var glow := ShaderMaterial.new()
	glow.shader=ShoreResourceCatalog.get_resource("res://shaders/effects/signal_glow.gdshader") as Shader
	glow.set_shader_parameter("glow_color",Vector3(color.r,color.g,color.b))
	var halo_mesh:=ShoreGeometry.add_static_mesh(item,"SignalHalo",halo,glow,false)
	halo_mesh.visible=id=="red"
	var light := OmniLight3D.new()
	light.light_color=color
	light.light_energy=2.2
	light.omni_range=2.8
	light.position.y=0.22
	if id in ["green","amber"]:
		light.light_color=Color("cab6ac")
		light.light_energy=0.35
	item.add_child(light)
	signals[id]={"node":item,"label":label,"collected":false,"color":color}


func collect_signal(id: String) -> bool:
	if not signals.has(id) or signals[id].collected: return false
	signals[id].collected=true
	if id=="red":
		# Release a monumental object from its socket; it stays in the world.
		var item := signals[id].node as Node3D
		item.get_node("SignalHalo").visible=false
		var motion := item.create_tween()
		motion.tween_property(item,"rotation:z",-0.12,2.5).set_trans(Tween.TRANS_SINE)
		motion.parallel().tween_property(item,"position:y",item.position.y+2.0,3.0)
	else:
		var item := signals[id].node as Node3D
		var organ := item.get_node_or_null("LivingEye" if id=="amber" else "LivingBrain")
		if organ != null: organ.notify_pickup()
		item.visible=false
	if id=="green": get_node("DrownedSignal").visible=false
	if id=="green": _water_material.set_shader_parameter("lure_active",0.0)
	return true

func _build_wreck() -> void:
	var wreck := Node3D.new()
	wreck.name="DistantWreck"
	wreck.position=Vector3(-310,-4.5,-125)
	wreck.rotation=Vector3(0.055,-0.7,0.14)
	add_child(wreck)
	var iron := StandardMaterial3D.new()
	iron.albedo_color=Color("182323")
	iron.roughness=0.86
	var hull := SurfaceTool.new()
	hull.begin(Mesh.PRIMITIVE_TRIANGLES)
	var outline := [Vector3(-6,0,-24),Vector3(0,1,-34),Vector3(6,0,-24),Vector3(7,0,23),Vector3(-7,0,23)]
	for i in outline.size():
		var a: Vector3=outline[i]
		var b: Vector3=outline[(i+1)%outline.size()]
		ShoreGeometry.add_triangle(hull,a,b,a+Vector3.UP*4)
		ShoreGeometry.add_triangle(hull,b,b+Vector3.UP*4,a+Vector3.UP*4)
		ShoreGeometry.add_triangle(hull,Vector3(0,4,0),a+Vector3.UP*4,b+Vector3.UP*4)
	hull.generate_normals()
	ShoreGeometry.add_static_mesh(wreck,"BrokenHull",hull.commit(),iron,false)
	for spec in [[Vector3(0,6.5,12),Vector3(9,5,12)],[Vector3(0,11,14),Vector3(6,4,6)],
		[Vector3(0,9,0),Vector3(2,10,3)],[Vector3(0,13,-17),Vector3(0.32,18,0.32)],
		[Vector3(0,19,-17),Vector3(11,0.22,0.22)]]:
		var box := BoxMesh.new()
		box.size=spec[1]
		var piece := ShoreGeometry.add_static_mesh(wreck,"SilentSuperstructure",box,iron,false)
		piece.position=spec[0]
