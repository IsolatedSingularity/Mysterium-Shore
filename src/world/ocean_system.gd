class_name ShoreOcean
extends Node3D

const WATER_SHADER_PATH := "res://shaders/environment/water.gdshader"
const FOAM_SHADER_PATH := "res://shaders/environment/shore_foam.gdshader"
const FOAM_TEXTURE_PATH := "res://assets/textures/environment/water/water_foam.png"
const SHORE_FOAM_TEXTURE_PATH := "res://assets/textures/environment/water/shore_foam.png"

var _road_curve: Callable
var _water_material: ShaderMaterial
var _foam_materials: Array[ShaderMaterial] = []


func build(road_curve: Callable) -> void:
	_road_curve = road_curve
	name = "Ocean"
	_build_ocean()
	_build_shore_breakers()


func update_weather(wind_strength: float, wind_direction: Vector2, rain_intensity: float) -> void:
	if _water_material != null:
		_water_material.set_shader_parameter("wind_strength", wind_strength)
		_water_material.set_shader_parameter("wind_direction", wind_direction)
		_water_material.set_shader_parameter("storm_factor", rain_intensity)
	for material in _foam_materials:
		material.set_shader_parameter("wind_strength", wind_strength)
		material.set_shader_parameter("wind_direction", wind_direction)


func _build_ocean() -> void:
	var water := MeshInstance3D.new()
	water.name = "ColdSea"
	water.mesh = _make_ocean_mesh()

	_water_material = ShaderMaterial.new()
	_water_material.shader = ShoreResourceCatalog.get_resource(WATER_SHADER_PATH) as Shader
	_water_material.set_shader_parameter("deep_color", Vector3(0.006, 0.026, 0.046))
	_water_material.set_shader_parameter("mid_color", Vector3(0.028, 0.102, 0.142))
	_water_material.set_shader_parameter("foam_tint", Vector3(0.72, 0.84, 0.87))
	_water_material.set_shader_parameter("foam_texture", ShoreResourceCatalog.get_resource(FOAM_TEXTURE_PATH))
	water.material_override = _water_material
	add_child(water)


func _make_ocean_mesh() -> ArrayMesh:
	# A triangulated sea grid reaches beyond the route. Skipped cells leave the
	# terminal rift physically open while retaining distant ocean beyond it.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var columns := 72
	var rows := 72
	for row in rows:
		var z0 := lerpf(-255.0, 465.0, float(row) / rows)
		var z1 := lerpf(-255.0, 465.0, float(row + 1) / rows)
		var center := float(_road_curve.call((z0 + z1) * 0.5))
		for column in columns:
			var x0 := lerpf(-635.0, 85.0, float(column) / columns)
			var x1 := lerpf(-635.0, 85.0, float(column + 1) / columns)
			if z0 >= 135.0 and x1 > center - 98.0:
				continue
			var a := Vector3(x0, -3.72, z0)
			var b := Vector3(x1, -3.72, z0)
			var c := Vector3(x0, -3.72, z1)
			var d := Vector3(x1, -3.72, z1)
			ShoreGeometry.add_triangle(st, a, c, b)
			ShoreGeometry.add_triangle(st, b, c, d)
	st.generate_normals()
	return st.commit()


func _build_shore_breakers() -> void:
	var foam_texture := ShoreResourceCatalog.get_resource(SHORE_FOAM_TEXTURE_PATH) as Texture2D
	var specs := [
		[-18.8, 0.72, -3.18, 0.80],
		[-21.0, 0.88, -3.34, 0.62],
		[-23.6, 1.04, -3.48, 0.46],
	]
	for index in specs.size():
		var spec: Array = specs[index]
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.name = "ShoreBreaker_%02d" % index
		mesh_instance.mesh = _make_foam_ribbon(float(spec[0]), float(spec[1]), float(spec[2]))
		var material := ShaderMaterial.new()
		material.shader = ShoreResourceCatalog.get_resource(FOAM_SHADER_PATH) as Shader
		material.set_shader_parameter("foam_texture", foam_texture)
		material.set_shader_parameter("opacity", float(spec[3]))
		material.set_shader_parameter("phase_offset", float(index) * 0.31)
		mesh_instance.material_override = material
		_foam_materials.append(material)
		add_child(mesh_instance)


func _make_foam_ribbon(offset: float, half_width: float, y: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 112
	for i in segments:
		var t0 := float(i) / segments
		var t1 := float(i + 1) / segments
		var z0 := lerpf(-78.0, 136.0, t0)
		var z1 := lerpf(-78.0, 136.0, t1)
		var x0 := float(_road_curve.call(z0)) + offset
		var x1 := float(_road_curve.call(z1)) + offset
		var a := Vector3(x0 - half_width, y, z0)
		var b := Vector3(x0 + half_width, y, z0)
		var c := Vector3(x1 - half_width, y, z1)
		var d := Vector3(x1 + half_width, y, z1)
		st.set_uv(Vector2(t0 * 34.0, 0.0)); st.add_vertex(a)
		st.set_uv(Vector2(t1 * 34.0, 0.0)); st.add_vertex(c)
		st.set_uv(Vector2(t0 * 34.0, 1.0)); st.add_vertex(b)
		st.set_uv(Vector2(t0 * 34.0, 1.0)); st.add_vertex(b)
		st.set_uv(Vector2(t1 * 34.0, 0.0)); st.add_vertex(c)
		st.set_uv(Vector2(t1 * 34.0, 1.0)); st.add_vertex(d)
	st.generate_normals()
	return st.commit()
