class_name ShoreAbyss
extends Node3D

signal player_fell(body: Node3D)

const ROAD_END_Z := 142.0
const Z_MAX := 340.0
const ABYSS_GROUND_SHADER_PATH := "res://shaders/environment/abyss_ground.gdshader"

var _road_curve: Callable
var _fissure_material: StandardMaterial3D
var _approach_material: StandardMaterial3D
var _inner_glow: OmniLight3D
var _influence := 0.0
var _wind_strength := 0.45
var _wind_direction := Vector2(-0.7, 0.2)
var _timer := 0.0


func build(road_curve: Callable) -> void:
	_road_curve = road_curve
	name = "Abyss"
	_build_chasm_bed()
	_build_broken_lip()
	_build_hanging_ribs()
	_build_maw_fissures()
	_build_approach_veins()
	_build_depth_mist()
	_build_fall_trigger()


func _process(delta: float) -> void:
	_timer += delta
	var pulse := 0.82 + sin(_timer * 0.63) * 0.18
	if _fissure_material != null:
		_fissure_material.emission_energy_multiplier = lerpf(0.25, 5.8, _influence) * pulse
	if _approach_material != null:
		_approach_material.emission_energy_multiplier = lerpf(0.02, 2.1, _influence) * pulse
	if _inner_glow != null:
		_inner_glow.light_energy = lerpf(0.20, 1.8, _influence) * pulse


func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)


func update_weather(wind_strength: float, wind_direction: Vector2) -> void:
	_wind_strength = wind_strength
	_wind_direction = wind_direction


func _road_center(z: float) -> float:
	return float(_road_curve.call(z))


func _build_chasm_bed() -> void:
	var rings := _maw_rings()
	var segments := 56
	var shell := Node3D.new()
	shell.name = "AbyssChasmBed"
	add_child(shell)
	for ring_index in rings.size() - 1:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for segment in segments:
			var a := _maw_point(ring_index, segment, segments)
			var b := _maw_point(ring_index, segment + 1, segments)
			var c := _maw_point(ring_index + 1, segment, segments)
			var d := _maw_point(ring_index + 1, segment + 1, segments)
			ShoreGeometry.add_triangle(st, a, c, b)
			ShoreGeometry.add_triangle(st, b, c, d)
		st.generate_normals()
		var band_material := _make_abyss_ground_material()
		var depth_factor := float(ring_index) / float(rings.size() - 2)
		var band_pulse := 0.82 + float(ring_index % 2) * 0.18
		band_material.set_shader_parameter("rim_color", Vector3(0.075, 0.095, 0.105) * band_pulse)
		band_material.set_shader_parameter("depth_color", Vector3(0.002, 0.008, 0.012).lerp(Vector3(0.012, 0.005, 0.009), depth_factor * 0.55))
		band_material.set_shader_parameter("mineral_color", Vector3(0.018, 0.22, 0.27).lerp(Vector3(0.22, 0.035, 0.045), float(ring_index % 2) * 0.34))
		ShoreGeometry.add_static_mesh(shell, "AbyssChamberBand_%d" % ring_index, st.commit(), band_material, false)
	var void_core := Node3D.new()
	void_core.name = "AbyssVoidCore"
	add_child(void_core)
	var void_material := StandardMaterial3D.new()
	void_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	void_material.albedo_color = Color("000204")
	void_material.emission_enabled = true
	void_material.emission = Color("01080b")
	void_material.emission_energy_multiplier = 0.08
	var core_specs := [
		[Vector3(_road_center(210.0), -116.0, 210.0), Vector3(43.0, 20.0, 37.0)],
		[Vector3(_road_center(222.0), -224.0, 222.0), Vector3(76.0, 27.0, 62.0)],
		[Vector3(_road_center(240.0), -392.0, 240.0), Vector3(118.0, 36.0, 94.0)],
	]
	for index in core_specs.size():
		var spec: Array = core_specs[index]
		var core_mesh := SphereMesh.new()
		core_mesh.radius = 1.0
		core_mesh.height = 2.0
		core_mesh.radial_segments = 18
		core_mesh.rings = 10
		var core := MeshInstance3D.new()
		core.name = "VoidBody_%d" % index
		core.mesh = core_mesh
		core.position = spec[0] as Vector3
		core.scale = spec[1] as Vector3
		core.material_override = void_material
		void_core.add_child(core)


func _maw_rings() -> Array[Vector4]:
	# y, x radius, z radius, z center. Alternating contractions and expansions
	# form real overhangs and chambers instead of a textured descending plane.
	return [
		Vector4(-2.0, 72.0, 53.0, 195.0),
		Vector4(-24.0, 50.0, 37.0, 200.0),
		Vector4(-62.0, 90.0, 67.0, 207.0),
		Vector4(-118.0, 43.0, 41.0, 213.0),
		Vector4(-194.0, 104.0, 84.0, 220.0),
		Vector4(-286.0, 62.0, 57.0, 229.0),
		Vector4(-414.0, 132.0, 108.0, 240.0),
	]


func _maw_point(ring_index: int, segment: int, segments: int) -> Vector3:
	var ring := _maw_rings()[ring_index]
	var angle := float(segment % segments) * TAU / float(segments)
	var scar := 1.0 + sin(angle * 5.0 + float(ring_index) * 1.7) * 0.075 + cos(angle * 11.0 - float(ring_index)) * 0.035
	var x := _road_center(ring.w) + cos(angle) * ring.y * scar
	var z := ring.w + sin(angle) * ring.z * scar
	var y := ring.x + sin(angle * 7.0 + float(ring_index) * 2.1) * (1.4 + float(ring_index) * 0.9)
	return Vector3(x, y, z)


func _build_hanging_ribs() -> void:
	var material := _make_abyss_ground_material()
	var ribs := Node3D.new()
	ribs.name = "AbyssHangingRibs"
	add_child(ribs)
	var segments := 56
	for index in 52:
		var ring_index := 1 + index % 4
		var segment := (index * 17 + ring_index * 5) % segments
		var anchor := _maw_point(ring_index, segment, segments)
		var angle := float(segment) * TAU / float(segments)
		var length := 8.0 + fmod(float(index) * 7.3, 31.0)
		if index % 6 == 0:
			length += 34.0
		var inward := Vector3(-cos(angle) * 0.72, -0.64, -sin(angle) * 0.72).normalized()
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = 0.9 + float(index % 4) * 0.38 + (4.2 if index % 6 == 0 else 0.0)
		mesh.top_radius = 0.05
		mesh.height = length
		mesh.radial_segments = 6
		var rib := MeshInstance3D.new()
		rib.name = "MawTooth_%02d" % index
		rib.mesh = mesh
		rib.material_override = material
		rib.position = anchor + inward * length * 0.5
		rib.quaternion = Quaternion(Vector3.UP, inward)
		ribs.add_child(rib)


func _build_maw_fissures() -> void:
	var fissure_root := Node3D.new()
	fissure_root.name = "AbyssColdFissures"
	add_child(fissure_root)
	_fissure_material = _make_emissive_material(Color(0.025, 0.21, 0.25, 0.92), Color(0.02, 0.52, 0.62), 0.25)
	var segments := 56
	for line in 14:
		var segment := (line * 19 + 3) % segments
		var angle := float(segment) * TAU / float(segments)
		var reveal_offset := Vector3(-cos(angle), 0.0, -sin(angle)) * 1.2
		for ring_index in 5:
			var start := _maw_point(ring_index, segment + ring_index * 2, segments) + reveal_offset
			var finish := _maw_point(ring_index + 1, segment + (ring_index + 1) * 2, segments) + reveal_offset
			_add_fissure_segment(fissure_root, start, finish, 0.24 + float(line % 3) * 0.12)
	_inner_glow = OmniLight3D.new()
	_inner_glow.name = "AbyssInnerGlow"
	_inner_glow.light_color = Color("276c7d")
	_inner_glow.light_energy = 0.45
	_inner_glow.omni_range = 110.0
	_inner_glow.omni_attenuation = 1.45
	_inner_glow.position = Vector3(_road_center(211.0), -176.0, 211.0)
	add_child(_inner_glow)


func _add_fissure_segment(parent: Node3D, start: Vector3, finish: Vector3, radius: float) -> void:
	var direction := finish - start
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.52
	mesh.bottom_radius = radius
	mesh.height = direction.length()
	mesh.radial_segments = 5
	var fissure := MeshInstance3D.new()
	fissure.name = "DepthVein"
	fissure.mesh = mesh
	fissure.material_override = _fissure_material
	fissure.position = start.lerp(finish, 0.5)
	fissure.quaternion = Quaternion(Vector3.UP, direction.normalized())
	parent.add_child(fissure)


func _floor_point(z: float, offset: float) -> Vector3:
	var t := clampf((z - (ROAD_END_Z + 1.0)) / (Z_MAX - ROAD_END_Z - 1.0), 0.0, 1.0)
	var depth := -5.0 - pow(t, 0.82) * 101.0
	var center_trench := -13.0 * exp(-pow(offset / 31.0, 2.0)) * smoothstep(0.08, 0.62, t)
	var broken := sin(z * 0.29 + offset * 0.18) * 2.8 + cos(z * 0.67 - offset * 0.13) * 1.2
	return Vector3(_road_center(z) + offset, depth + center_trench + broken, z)


func _build_broken_lip() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 11:
		var x0 := _road_center(ROAD_END_Z) - 4.25 + float(index) * 8.5 / 11.0
		var x1 := _road_center(ROAD_END_Z) - 4.25 + float(index + 1) * 8.5 / 11.0
		var back0 := ROAD_END_Z - 0.52 + sin(float(index) * 2.7) * 0.28
		var back1 := ROAD_END_Z - 0.48 + cos(float(index) * 1.9) * 0.24
		var front0 := ROAD_END_Z + 0.56 + sin(float(index) * 2.1) * 0.42
		var front1 := ROAD_END_Z + 0.58 + cos(float(index) * 1.7) * 0.38
		var y0 := 0.02 + sin(float(index) * 1.4) * 0.045
		var y1 := 0.02 + cos(float(index) * 1.7) * 0.045
		ShoreGeometry.add_triangle(st, Vector3(x0, y0, back0), Vector3(x1, y1, back1), Vector3(x0, y0, front0))
		ShoreGeometry.add_triangle(st, Vector3(x0, y0, front0), Vector3(x1, y1, back1), Vector3(x1, y1, front1))
		ShoreGeometry.add_triangle(st, Vector3(x0, y0, front0), Vector3(x1, y1, front1), Vector3(x0, y0 - 0.65, front0))
		ShoreGeometry.add_triangle(st, Vector3(x1, y1, front1), Vector3(x1, y1 - 0.65, front1), Vector3(x0, y0 - 0.65, front0))
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self, "AbyssBrokenRoadLip", st.commit(), ShoreGeometry.make_ps1_material(Color("222b30"), Color("080f14"), 1.55, 0.18, 0.58), false)


func _build_side_walls() -> void:
	var material := _make_abyss_ground_material()
	for side in [-1.0, 1.0]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var wall_offsets := PackedFloat32Array([24.0, 36.0, 50.0, 66.0, 82.0, 96.0])
		for index in 28:
			var z0 := ROAD_END_Z + 1.0 + float(index) * 4.0
			var z1 := z0 + 4.2
			for lateral in wall_offsets.size() - 1:
				var offset0 := wall_offsets[lateral]
				var offset1 := wall_offsets[lateral + 1]
				var lift0 := pow(float(lateral) / float(wall_offsets.size() - 1), 1.15) * 46.0
				var lift1 := pow(float(lateral + 1) / float(wall_offsets.size() - 1), 1.15) * 46.0
				var rough0 := sin(z0 * 0.23 + offset0 * 0.17) * 1.8
				var rough1 := sin(z1 * 0.23 + offset1 * 0.17) * 1.8
				var a := _floor_point(z0, side * offset0) + Vector3(0.0, lift0 + rough0, 0.0)
				var b := _floor_point(z0, side * offset1) + Vector3(0.0, lift1 - rough0 * 0.4, 0.0)
				var c := _floor_point(z1, side * offset0) + Vector3(0.0, lift0 + rough1, 0.0)
				var d := _floor_point(z1, side * offset1) + Vector3(0.0, lift1 - rough1 * 0.4, 0.0)
				ShoreGeometry.add_triangle(st, a, c, b)
				ShoreGeometry.add_triangle(st, b, c, d)
		st.generate_normals()
		ShoreGeometry.add_static_mesh(self, "AbyssSideWall", st.commit(), material, false)


func _build_spires() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.18
	mesh.bottom_radius = 0.82
	mesh.height = 1.0
	mesh.radial_segments = 5
	var material := _make_abyss_ground_material()
	for index in 26:
		var t := float(index) / 25.0
		var z := ROAD_END_Z + 9.0 + t * 104.0 + sin(float(index) * 2.2) * 4.6
		var side := -1.0 if index % 2 == 0 else 1.0
		var offset := side * (18.0 + fmod(float(index) * 13.0, 62.0))
		var base := _floor_point(z, offset)
		var height := 12.0 + fmod(float(index) * 6.7, 34.0)
		var spire := MeshInstance3D.new()
		spire.name = "AbyssRiftSpire_%02d" % index
		spire.mesh = mesh
		spire.material_override = material
		spire.scale = Vector3(1.3 + float(index % 3) * 0.32, height, 1.3 + float((index + 1) % 3) * 0.28)
		spire.position = base + Vector3(0.0, height * 0.5, 0.0)
		spire.rotation.z = sin(float(index) * 1.7) * 0.09
		add_child(spire)


func _build_fissures() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for line in 9:
		var offset := -52.0 + float(line) * 13.0
		for zi in 38:
			var z0 := ROAD_END_Z + 6.0 + float(zi) * 2.7
			var z1 := z0 + 2.8
			var x0 := _road_center(z0) + offset + sin(float(zi) * 1.6 + line) * 2.2
			var x1 := _road_center(z1) + offset + sin(float(zi) * 1.6 + line + 0.7) * 2.2
			var y0 := _floor_point(z0, offset).y + 0.34
			var y1 := _floor_point(z1, offset).y + 0.34
			var width := 0.10 + float(line % 2) * 0.06
			ShoreGeometry.add_triangle(st, Vector3(x0 - width, y0, z0), Vector3(x1 - width, y1, z1), Vector3(x0 + width, y0, z0))
			ShoreGeometry.add_triangle(st, Vector3(x0 + width, y0, z0), Vector3(x1 - width, y1, z1), Vector3(x1 + width, y1, z1))
	st.generate_normals()
	_fissure_material = _make_emissive_material(Color(0.08, 0.44, 0.51, 0.90), Color(0.04, 0.40, 0.49), 0.25)
	ShoreGeometry.add_static_mesh(self, "AbyssColdFissures", st.commit(), _fissure_material, false)
	_inner_glow = OmniLight3D.new()
	_inner_glow.name = "AbyssInnerGlow"
	_inner_glow.light_color = Color("276c7d")
	_inner_glow.light_energy = 0.45
	_inner_glow.omni_range = 155.0
	_inner_glow.omni_attenuation = 1.8
	_inner_glow.position = Vector3(_road_center(202.0), -62.0, 202.0)
	add_child(_inner_glow)


func _build_approach_veins() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 18:
		var z0 := 92.0 + float(index) * 2.65
		var z1 := z0 + 2.8
		var side := -1.0 if index % 3 == 0 else 1.0
		var offset0 := side * (1.3 + fmod(float(index) * 0.71, 2.3))
		var offset1 := offset0 + sin(float(index) * 2.1) * 0.72
		var width := 0.025 + float(index % 2) * 0.018
		var x0 := _road_center(z0) + offset0
		var x1 := _road_center(z1) + offset1
		ShoreGeometry.add_triangle(st, Vector3(x0 - width, 0.108, z0), Vector3(x1 - width, 0.108, z1), Vector3(x0 + width, 0.108, z0))
		ShoreGeometry.add_triangle(st, Vector3(x0 + width, 0.108, z0), Vector3(x1 - width, 0.108, z1), Vector3(x1 + width, 0.108, z1))
	st.generate_normals()
	_approach_material = _make_emissive_material(Color(0.05, 0.23, 0.27, 0.72), Color(0.03, 0.29, 0.34), 0.02)
	ShoreGeometry.add_static_mesh(self, "AbyssApproachVeins", st.commit(), _approach_material, false)


func _make_emissive_material(color: Color, emission: Color, energy: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = emission
	material.emission_energy_multiplier = energy
	return material


func _make_abyss_ground_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(ABYSS_GROUND_SHADER_PATH) as Shader
	material.set_shader_parameter("rim_color", Vector3(0.10, 0.165, 0.185))
	material.set_shader_parameter("depth_color", Vector3(0.006, 0.022, 0.032))
	material.set_shader_parameter("mineral_color", Vector3(0.03, 0.22, 0.27))
	return material


func _build_depth_mist() -> void:
	var motes := GPUParticles3D.new()
	motes.name = "AbyssDepthMistVolume"
	motes.amount = 680
	motes.lifetime = 13.0
	motes.randomness = 0.92
	motes.preprocess = 13.0
	motes.local_coords = true
	motes.visibility_aabb = AABB(Vector3(-92.0, -218.0, -78.0), Vector3(184.0, 300.0, 156.0))
	motes.position = Vector3(_road_center(205.0), -166.0, 205.0)
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(74.0, 132.0, 62.0)
	process.direction = Vector3(0.08, 1.0, -0.03)
	process.spread = 76.0
	process.initial_velocity_min = 0.25
	process.initial_velocity_max = 1.8
	process.gravity = Vector3(0.0, 0.08, 0.0)
	process.scale_min = 0.08
	process.scale_max = 0.58
	motes.process_material = process
	var mote_mesh := SphereMesh.new()
	mote_mesh.radius = 0.16
	mote_mesh.height = 0.32
	mote_mesh.radial_segments = 5
	mote_mesh.rings = 3
	var mote_material := StandardMaterial3D.new()
	mote_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mote_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mote_material.albedo_color = Color(0.18, 0.48, 0.56, 0.34)
	mote_mesh.material = mote_material
	motes.draw_pass_1 = mote_mesh
	add_child(motes)


func _build_fall_trigger() -> void:
	var trigger := Area3D.new()
	trigger.name = "AbyssFallTrigger"
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(210.0, 18.0, 126.0)
	collision.shape = box
	trigger.position = Vector3(_road_center(ROAD_END_Z + 42.0), -52.0, ROAD_END_Z + 42.0)
	trigger.add_child(collision)
	add_child(trigger)
	trigger.body_entered.connect(func(body: Node3D):
		if body.name == "Player":
			player_fell.emit(body)
	)
