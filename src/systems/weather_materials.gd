extends RefCounted
## Bounded material application. Routes, meshes, colliders and water are untouched.
const ROOT := "res://assets/textures/environment/r4b/"
const SHADER := "res://shaders/environment/weathered_material.gdshader"
var materials: Array[ShaderMaterial] = []

func make_set(asset: String, metres: float, tint: Color, porosity: float, film: float, path_root: String=ROOT) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader=load(SHADER)
	mat.set_shader_parameter("wet_sky",load("res://assets/sky/cannon_1k.hdr"))
	mat.set_shader_parameter("albedo_map",load(path_root+asset+"_diff_1k.jpg"))
	mat.set_shader_parameter("normal_map",load(path_root+asset+"_nor_gl_1k.jpg"))
	var rough := path_root+asset+"_rough_1k.jpg"
	mat.set_shader_parameter("has_roughness",ResourceLoader.exists(rough))
	if ResourceLoader.exists(rough): mat.set_shader_parameter("roughness_map",load(rough))
	mat.set_shader_parameter("tile_metres",metres)
	mat.set_shader_parameter("tint",Vector3(tint.r,tint.g,tint.b))
	mat.set_shader_parameter("porosity",porosity)
	mat.set_shader_parameter("film_capacity",film)
	materials.append(mat)
	return mat

func configure(world: Node3D) -> Array[ShaderMaterial]:
	var road := world.get_node("Terrain/AsphaltBed") as MeshInstance3D
	road.material_override=make_set("asphalt_02",3.0,Color(0.90,0.94,0.95),0.72,0.75)
	var wood := make_set("wood_planks_grey",1.5,Color(0.90,0.82,0.65),0.95,0.30)
	wood.set_shader_parameter("timber",true)
	var trail := world.get_node("Terrain/HillMaintenanceSteps")
	for node in trail.get_children():
		if node is MeshInstance3D and node.material_override is ShaderMaterial:
			var old := node.material_override as ShaderMaterial
			if old.shader.resource_path=="res://shaders/environment/ps1_surface.gdshader": node.material_override=wood
	# Existing photographed rock is reused only on the coastal geological owner.
	var rock := make_set("rock_face_03",4.0,Color(0.92,0.95,0.92),0.75,0.48,"res://assets/textures/environment/chasm/")
	world.get_node("Terrain/CliffMass").material_override=rock
	var shore: ShaderMaterial=world.get_node("Terrain/ShingleShore").material_override
	shore.set_shader_parameter("sand_albedo",load("res://assets/textures/environment/sediment/damp_sand_diff_1k.jpg"))
	for family in ["beach","shingle"]:
		var asset: String="sand_02" if family=="beach" else "coast_sand_03"
		for channel in {"albedo":"diff","normal":"nor_gl","rough":"rough"}:
			var suffix: String={"albedo":"diff","normal":"nor_gl","rough":"rough"}[channel]
			shore.set_shader_parameter(family+"_"+channel,load("res://assets/textures/environment/beach_review/"+asset+"_"+suffix+"_1k.jpg"))
	materials.append(shore)
	shore.set_shader_parameter("drainage_center",preload("res://src/world/coastal_drainage.gd").CENTER)
	# Retain the existing rail's authored color/wear and geometry. Its zinc/steel
	# surface sheds water without the porous asphalt darkening or tread texture.
	for node in world.get_node("Terrain").get_children():
		if node is MeshInstance3D and str(node.name).begins_with("WeatheredRail"):
			var metal: ShaderMaterial=node.material_override.duplicate()
			metal.set_shader_parameter("weather_metal",true)
			metal.set_shader_parameter("wet_sky",load("res://assets/sky/cannon_1k.hdr"))
			node.material_override=metal
			materials.append(metal)
	for node in world.get_node("Terrain").get_children():
		if node is MeshInstance3D and str(node.name).begins_with("ShoulderGravel"):
			var gravel: ShaderMaterial=node.material_override.duplicate()
			gravel.set_shader_parameter("rain_gravel",true)
			node.material_override=gravel;materials.append(gravel)
	# Vehicle paint keeps the admitted texture; only exposed upper panels carry film.
	for vehicle in ["BreakdownSedan","AbandonedWagon","BurnedOverlookCar"]:
		var owner=world.get_node("Props").get_node(vehicle)
		var meshes: Array=owner.find_children("*","MeshInstance3D",true,false)
		if owner is MeshInstance3D: meshes.append(owner)
		for mesh in meshes:
			for surface in mesh.mesh.get_surface_count():
				var old=mesh.get_surface_override_material(surface)
				if not old is ShaderMaterial: continue
				var paint: ShaderMaterial=old.duplicate()
				paint.set_shader_parameter("weather_vehicle",true)
				paint.set_shader_parameter("wet_sky",load("res://assets/sky/cannon_1k.hdr"))
				mesh.set_surface_override_material(surface,paint);materials.append(paint)
	return materials
