class_name ShoreLighthouse
extends Node3D

## The landmark is deliberately beyond the normal coastal scale. It stays a
## readable silhouette from the road, but its apparent size comes from the
## 470-kilometre shaft rather than a near-camera prop.
const ISLAND_POSITION := Vector3(-520000.0, -180.0, 45000.0)
const ISLAND_HEIGHT := 520.0
const TOWER_HEIGHT := 470880.0
const PROFILE_TOP := 331.0
const HEIGHT_SCALE := TOWER_HEIGHT / PROFILE_TOP
const RADIUS_SCALE := 1200.0
const MAX_BEND_RADIANS := 1.5707963268
const WATCH_START_INFLUENCE := 0.72
const BEAM_SHADER_PATH := "res://shaders/effects/lighthouse_beam.gdshader"
const MONOLITH_SHADER_PATH := "res://shaders/environment/lighthouse_monolith.gdshader"

var _beacon_pivot: Node3D
var _timer := 0.0
var _lantern_glow: OmniLight3D
var _influence := 0.0
var _watch_influence := 0.0
var _watcher_position := Vector3.ZERO
var _monolith_materials: Array[ShaderMaterial] = []


func build() -> void:
	name = "LighthouseLandmark"
	_build_sea_stack()
	_build_colossal_tower()
	_build_beacon()


func _process(delta: float) -> void:
	_timer += delta
	if _beacon_pivot != null:
		_beacon_pivot.rotation.y = _timer * (TAU / 18.5)
		_beacon_pivot.rotation.x = sin(_timer * 0.11) * 0.006 - 0.018
	if _lantern_glow != null:
		_lantern_glow.light_energy = 28.0 + sin(_timer * 0.74) * 2.0 + _influence * 4.0


func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)


func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	_watch_influence = smoothstep(WATCH_START_INFLUENCE, 1.0, clampf(influence, 0.0, 1.0))
	_watcher_position = watcher_position
	for material in _monolith_materials:
		material.set_shader_parameter("watch_influence", _watch_influence)
		material.set_shader_parameter("watcher_position", _watcher_position)
	if _beacon_pivot != null:
		_beacon_pivot.position = _curve_point(_straight_lantern_position())


func get_landmark_target() -> Vector3:
	var straight_target := _tower_base_position() + Vector3(0.0, TOWER_HEIGHT * 0.53, 0.0)
	return _curve_point(straight_target)


func get_watch_angle_degrees() -> float:
	return rad_to_deg(MAX_BEND_RADIANS * _watch_influence)


func _tower_base_position() -> Vector3:
	return ISLAND_POSITION + Vector3(0.0, ISLAND_HEIGHT, 0.0)


func _straight_lantern_position() -> Vector3:
	return _tower_base_position() + Vector3(0.0, 293.0 * HEIGHT_SCALE, 0.0)


func _curve_point(straight_position: Vector3) -> Vector3:
	if _watch_influence <= 0.0001:
		return straight_position
	var tower_base := _tower_base_position()
	var flat_direction := Vector2(_watcher_position.x - tower_base.x, _watcher_position.z - tower_base.z)
	if flat_direction.length_squared() < 0.0001:
		flat_direction = Vector2.RIGHT
	flat_direction = flat_direction.normalized()
	var normalized_height := clampf((straight_position.y - tower_base.y) / TOWER_HEIGHT, 0.0, 1.0)
	var total_angle := MAX_BEND_RADIANS * _watch_influence
	var arc_radius := TOWER_HEIGHT / maxf(total_angle, 0.0001)
	var local_angle := total_angle * normalized_height
	var offset := arc_radius * (1.0 - cos(local_angle))
	var curved_height := arc_radius * sin(local_angle)
	var side_direction := Vector2(-flat_direction.y, flat_direction.x)
	var head_tilt := TOWER_HEIGHT * 0.14 * _watch_influence * pow(normalized_height, 3.0)
	return Vector3(tower_base.x + flat_direction.x * offset + side_direction.x * head_tilt, tower_base.y + curved_height, tower_base.z + flat_direction.y * offset + side_direction.y * head_tilt)


func _build_sea_stack() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 28
	for index in segments:
		var angle0 := float(index) * TAU / segments
		var angle1 := float(index + 1) * TAU / segments
		var noise0 := sin(angle0 * 3.0) * 7.0 + cos(angle0 * 7.0) * 3.2
		var noise1 := sin(angle1 * 3.0) * 7.0 + cos(angle1 * 7.0) * 3.2
		var bottom0 := Vector3(cos(angle0) * (1720.0 + noise0 * 14.0), 0.0, sin(angle0) * (1720.0 + noise0 * 14.0))
		var bottom1 := Vector3(cos(angle1) * (1720.0 + noise1 * 14.0), 0.0, sin(angle1) * (1720.0 + noise1 * 14.0))
		var top0 := Vector3(cos(angle0) * (1080.0 + noise0 * 5.5), ISLAND_HEIGHT + sin(angle0 * 5.0) * 30.0, sin(angle0) * (1080.0 + noise0 * 5.5))
		var top1 := Vector3(cos(angle1) * (1080.0 + noise1 * 5.5), ISLAND_HEIGHT + sin(angle1 * 5.0) * 30.0, sin(angle1) * (1080.0 + noise1 * 5.5))
		ShoreGeometry.add_triangle(st, bottom0, top0, bottom1)
		ShoreGeometry.add_triangle(st, bottom1, top0, top1)
		ShoreGeometry.add_triangle(st, Vector3(0.0, ISLAND_HEIGHT + 1.0, 0.0), top0, top1)
	st.generate_normals()
	var island := ShoreGeometry.add_static_mesh(self, "LighthouseSeaStack", st.commit(), ShoreGeometry.make_ps1_material(Color("202a2e"), Color("0a1217"), 0.26, 0.10, 0.35), false)
	island.position = ISLAND_POSITION
	# Narrow satellite stacks make the island silhouette feel geological rather
	# than like a single oversized cylinder.
	for index in 9:
		var stack := MeshInstance3D.new()
		stack.name = "SeaStackSpire_%02d" % index
		var mesh := CylinderMesh.new()
		mesh.top_radius = 9.0 + float(index % 2) * 4.0
		mesh.bottom_radius = 38.0 + float(index % 3) * 11.5
		mesh.height = 180.0 + float(index % 4) * 60.0
		mesh.radial_segments = 9
		stack.mesh = mesh
		stack.material_override = ShoreGeometry.make_ps1_material(Color("182328"), Color("080e13"), 0.22, 0.12)
		var angle := float(index) * TAU / 9.0 + 0.3
		var radius := 1320.0 + float(index % 2) * 280.0
		stack.position = ISLAND_POSITION + Vector3(cos(angle) * radius, 30.0 + mesh.height * 0.5, sin(angle) * radius)
		stack.rotation.z = sin(angle * 2.0) * 0.055
		add_child(stack)


func _build_colossal_tower() -> void:
	var tower := Node3D.new()
	tower.name = "ColossalLighthouseTower"
	tower.position = _tower_base_position()
	add_child(tower)
	var stone := _make_monolith_material(Color("111719"), Color("020506"), 0.20)
	var pale := _make_monolith_material(Color("172124"), Color("050a0c"), 0.16)
	var iron := _make_monolith_material(Color("182326"), Color("060d10"), 0.24)
	_add_tower_segment(tower, "GraniteFoundation", 11.0, 22.0, 32.0, 29.0, stone, 20)
	_add_tower_segment(tower, "LowerMasonry", 92.0, 140.0, 29.0, 20.5, pale, 20)
	_add_tower_segment(tower, "SeamlessUpperShaft", 172.0, 20.0, 20.5, 19.2, pale, 20)
	_add_tower_segment(tower, "UpperMasonry", 228.0, 92.0, 19.2, 13.8, pale, 20)
	_add_tower_segment(tower, "GalleryDeck", 278.0, 6.0, 18.5, 18.5, iron, 20)
	_add_tower_segment(tower, "LanternRoom", 293.0, 24.0, 13.8, 13.8, _make_monolith_material(Color("9aa395"), Color("233337"), 0.18, Color("b8ddd5"), 2.4), 16)
	_add_tower_segment(tower, "LanternRoof", 309.0, 8.0, 16.0, 3.0, iron, 16)
	_add_tower_segment(tower, "RoofSpire", 321.0, 20.0, 1.2, 0.18, iron, 8)
	# Repeated windows provide a human-scale reference, which is essential for
	# the tower to register as impossibly large instead of merely close.
	var window_material := _make_monolith_material(Color("0b1418"), Color("04090c"), 0.38, Color("203c40"), 0.52)
	var window_spacing := 960.0
	var window_levels := int(floor((TOWER_HEIGHT - 800.0) / window_spacing))
	for level in window_levels:
		var y := 480.0 + float(level) * window_spacing
		var radius := lerpf(27.3 * RADIUS_SCALE, 15.4 * RADIUS_SCALE, y / TOWER_HEIGHT)
		for side in 2:
			var window := MeshInstance3D.new()
			window.name = "ScaleWindow_%02d_%d" % [level, side]
			var box := BoxMesh.new()
			box.size = Vector3(32.0, 58.0, 5.0)
			window.mesh = box
			window.material_override = window_material
			var angle := -0.62 + float(side) * 1.24
			window.position = Vector3(sin(angle) * radius, y, -cos(angle) * radius)
			window.rotation.y = angle
			tower.add_child(window)


func _add_tower_segment(parent: Node3D, node_name: String, center_y: float, height: float, bottom_radius: float, top_radius: float, material: Material, sides: int) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom_radius * RADIUS_SCALE
	mesh.top_radius = top_radius * RADIUS_SCALE
	mesh.height = height * HEIGHT_SCALE
	mesh.radial_segments = sides
	mesh.rings = maxi(4, int(ceil(mesh.height / 52.0)))
	instance.mesh = mesh
	instance.material_override = material
	instance.position.y = center_y * HEIGHT_SCALE
	parent.add_child(instance)


func _make_monolith_material(base: Color, accent: Color, texture_scale: float, emission: Color = Color.BLACK, emission_strength: float = 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(MONOLITH_SHADER_PATH) as Shader
	material.set_shader_parameter("base_color", Vector3(base.r, base.g, base.b))
	material.set_shader_parameter("accent_color", Vector3(accent.r, accent.g, accent.b))
	material.set_shader_parameter("emission_color", Vector3(emission.r, emission.g, emission.b))
	material.set_shader_parameter("emission_strength", emission_strength)
	material.set_shader_parameter("texture_scale", texture_scale)
	material.set_shader_parameter("tower_base_world", _tower_base_position())
	material.set_shader_parameter("tower_height", TOWER_HEIGHT)
	material.set_shader_parameter("watcher_position", _watcher_position)
	material.set_shader_parameter("watch_influence", _watch_influence)
	material.set_shader_parameter("max_bend_radians", MAX_BEND_RADIANS)
	_monolith_materials.append(material)
	return material


func _build_beacon() -> void:
	_beacon_pivot = Node3D.new()
	_beacon_pivot.name = "LighthouseBeaconPivot"
	_beacon_pivot.position = _straight_lantern_position()
	add_child(_beacon_pivot)
	_lantern_glow = OmniLight3D.new()
	_lantern_glow.name = "LanternRoomGlow"
	_lantern_glow.light_color = Color("fff0c6")
	_lantern_glow.light_energy = 24.0
	_lantern_glow.omni_range = 33600.0
	_lantern_glow.omni_attenuation = 1.4
	_beacon_pivot.add_child(_lantern_glow)
	var spotlight := SpotLight3D.new()
	spotlight.name = "LighthouseBeam"
	spotlight.light_color = Color("fff4d8")
	spotlight.light_energy = 165.0
	spotlight.spot_range = 1300000.0
	spotlight.spot_angle = 4.5
	spotlight.spot_attenuation = 0.92
	spotlight.shadow_enabled = false
	_beacon_pivot.add_child(spotlight)
	_add_beam_mesh(spotlight, "VolumetricCoreBeam", 1000000.0, 72.0, 11400.0, 0.043, 0.60, 3)
	_add_beam_mesh(spotlight, "VolumetricBloomCone", 1080000.0, 120.0, 24600.0, 0.010, 0.76, 4)


func _add_beam_mesh(parent: Node3D, node_name: String, length: float, source_radius: float, radius: float, opacity: float, softness: float, planes: int) -> void:
	var beam := MeshInstance3D.new()
	beam.name = node_name
	beam.mesh = _make_beam_fan_mesh(length, source_radius, radius, planes)
	beam.position = Vector3(0.0, 0.0, -length * 0.5)
	beam.rotation.x = -PI * 0.5
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(BEAM_SHADER_PATH) as Shader
	material.set_shader_parameter("beam_color", Vector3(1.0, 0.87, 0.57))
	material.set_shader_parameter("beam_opacity", opacity)
	material.set_shader_parameter("beam_softness", softness)
	material.set_shader_parameter("beam_length", length)
	material.set_shader_parameter("beam_radius", radius)
	material.set_shader_parameter("beam_source_radius", source_radius)
	beam.material_override = material
	parent.add_child(beam)


func _make_beam_fan_mesh(length: float, source_radius: float, end_radius: float, planes: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_length := length * 0.5
	for index in planes:
		var angle := float(index) * PI / float(planes)
		var radial := Vector3(cos(angle), 0.0, sin(angle))
		var source_center := Vector3(0.0, -half_length, 0.0)
		var end_center := Vector3(0.0, half_length, 0.0)
		var a := source_center - radial * source_radius
		var b := source_center + radial * source_radius
		var c := end_center - radial * end_radius
		var d := end_center + radial * end_radius
		ShoreGeometry.add_triangle(st, a, c, b)
		ShoreGeometry.add_triangle(st, b, c, d)
	st.generate_normals()
	return st.commit()
