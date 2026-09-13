class_name ShoreLighthouse
extends Node3D

## Bounded render scale. A continuous curve carries the crown and cross-sections.
const ISLAND_POSITION := Vector3(-44000.0, -90.0, 36000.0)
const ISLAND_HEIGHT := 0.0
const TOWER_HEIGHT := 84000.0
const RADIUS_SCALE := 5.1
const MAX_BEND_RADIANS := 102.0 * PI / 180.0
const BEND_START := 0.38
const CROWN_ROOT := 0.87
const WATCH_START_INFLUENCE := 0.62
const CROWN_T := 0.90
const MONOLITH_SHADER_PATH := "res://shaders/environment/lighthouse_monolith.gdshader"
const BEAM_SHADER_PATH := "res://shaders/effects/lighthouse_beam.gdshader"

var _watch_influence := 0.0
var _watcher_position := Vector3.ZERO
var _influence := 0.0
var _timer := 0.0
var _monolith_materials: Array[ShaderMaterial] = []
var _beacon_pivot: Node3D


func build() -> void:
	name = "LighthouseLandmark"
	var tower := Node3D.new()
	tower.name = "ColossalLighthouseTower"
	add_child(tower)
	var stone := _material(Color("535755"), 0.0)
	stone.set_shader_parameter("paint_bands", true)
	var iron := _material(Color("0c1518"), 0.0)
	var lamp := _material(Color("d8cda6"), 0.65)
	_segment(tower, "LowerMasonry", 0.0, 0.87, 1600.0, 600.0, stone, 128)
	_segment(tower, "GalleryCorbel", 0.85, 0.87, 600.0, 930.0, stone, 4)
	_segment(tower, "GalleryDeck", 0.87, 0.877, 950.0, 950.0, iron, 1)
	_segment(tower, "LanternRoom", 0.877, 0.922, 730.0, 730.0, lamp, 1)
	_segment(tower, "LanternRoof", 0.922, 0.940, 820.0, 75.0, iron, 1)
	_segment(tower, "RoofSpire", 0.940, 0.950, 50.0, 3.0, iron, 1)
	_segment(tower, "GalleryHandrail", 0.890, 0.892, 936.0, 936.0, iron, 1,Vector2.ZERO,false)
	for i in 32:
		var angle := TAU * float(i) / 32.0
		_segment(tower,"GalleryBaluster_%d"%i,0.877,0.891,9.0,9.0,iron,1,Vector2(cos(angle),sin(angle))*930.0)
	for i in 12:
		var angle := TAU * float(i) / 12.0
		_segment(tower, "LanternMullion_%d" % i, 0.877, 0.922, 22.0, 22.0, iron, 1, Vector2(cos(angle), sin(angle)) * 736.0)
	_batch_tower(tower)
	_build_beacon()

func _batch_tower(tower: Node3D) -> void:
	for material in _monolith_materials:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var first: MeshInstance3D
		for node in tower.get_children():
			if node is MeshInstance3D and node.material_override == material:
				st.append_from(node.mesh,0,node.transform)
				if first == null: first = node
				else: node.queue_free()
		if first != null:
			first.mesh = st.commit()


func _material(color: Color, emission: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(MONOLITH_SHADER_PATH) as Shader
	material.set_shader_parameter("base_color", Vector3(color.r, color.g, color.b))
	material.set_shader_parameter("emission_strength", emission)
	material.set_shader_parameter("tower_base", ISLAND_POSITION)
	material.set_shader_parameter("tower_height", TOWER_HEIGHT)
	material.set_shader_parameter("max_bend", MAX_BEND_RADIANS)
	_monolith_materials.append(material)
	return material


func _segment(parent: Node3D, label: String, start: float, finish: float, r0: float, r1: float, material: Material, rings: int, radial_offset := Vector2.ZERO, capped := true) -> void:
	r0 *= RADIUS_SCALE
	r1 *= RADIUS_SCALE
	radial_offset *= RADIUS_SCALE
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 32 if radial_offset == Vector2.ZERO else 6
	for ring in rings:
		var t0 := float(ring) / rings
		var t1 := float(ring + 1) / rings
		for side in sides:
			var a0 := TAU * float(side) / sides
			var a1 := TAU * float(side + 1) / sides
			var a := Vector3(cos(a0) * lerpf(r0, r1, t0) + radial_offset.x, lerpf(start, finish, t0) * TOWER_HEIGHT, sin(a0) * lerpf(r0, r1, t0) + radial_offset.y)
			var b := Vector3(cos(a1) * lerpf(r0, r1, t0) + radial_offset.x, a.y, sin(a1) * lerpf(r0, r1, t0) + radial_offset.y)
			var c := Vector3(cos(a0) * lerpf(r0, r1, t1) + radial_offset.x, lerpf(start, finish, t1) * TOWER_HEIGHT, sin(a0) * lerpf(r0, r1, t1) + radial_offset.y)
			var d := Vector3(cos(a1) * lerpf(r0, r1, t1) + radial_offset.x, c.y, sin(a1) * lerpf(r0, r1, t1) + radial_offset.y)
			ShoreGeometry.add_triangle(st, a, c, b)
			ShoreGeometry.add_triangle(st, b, c, d)
			if ring == 0 and capped:
				ShoreGeometry.add_triangle(st, Vector3(radial_offset.x, a.y, radial_offset.y), a, b)
			if ring == rings - 1 and capped:
				ShoreGeometry.add_triangle(st, Vector3(radial_offset.x, c.y, radial_offset.y), d, c)
	st.generate_normals()
	var instance := ShoreGeometry.add_static_mesh(parent, label, st.commit(), material, false)
	# Include all displaced positions in CPU culling, including the overhead crown.
	instance.custom_aabb = AABB(Vector3(-42000, -7000, -8000), Vector3(65000, 68000, 50000))
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)


func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	_watch_influence = smoothstep(WATCH_START_INFLUENCE, 1.0, influence)
	_watcher_position = watcher_position
	for material in _monolith_materials:
		material.set_shader_parameter("watch", _watch_influence)
		material.set_shader_parameter("watcher", watcher_position)


func _curve_point(t: float) -> Vector3:
	# Straight lower tower, then a constant-length arc through the upper half.
	# The broad radius carries a downward-facing rigid crown without folding.
	var bend := _watch_influence * MAX_BEND_RADIANS
	var s := clampf(t - BEND_START, 0.0, CROWN_ROOT - BEND_START)
	var toward := Vector3(_watcher_position.x-ISLAND_POSITION.x, 0, _watcher_position.z-ISLAND_POSITION.z).normalized()
	toward=toward.rotated(Vector3.UP,0.42)
	var angle := bend * s / (CROWN_ROOT - BEND_START)
	var center := ISLAND_POSITION + Vector3.UP * minf(t, CROWN_ROOT) * TOWER_HEIGHT
	if bend > 0.0001:
		var radius := TOWER_HEIGHT * (CROWN_ROOT - BEND_START) / bend
		center = ISLAND_POSITION + Vector3.UP * minf(t, BEND_START) * TOWER_HEIGHT
		center += Vector3.UP * radius * sin(angle) + toward * radius * (1.0-cos(angle))
	var tangent := Vector3.UP * cos(angle) + toward * sin(angle)
	return center + tangent * maxf(0.0, t-CROWN_ROOT) * TOWER_HEIGHT


func get_landmark_target() -> Vector3:
	return _curve_point(lerpf(0.43, CROWN_T, _watch_influence))


func get_watch_angle_degrees() -> float:
	var tangent := (_curve_point(0.901) - _curve_point(0.899)).normalized()
	return rad_to_deg(acos(clampf(tangent.dot(Vector3.UP), -1.0, 1.0)))


func _build_beacon() -> void:
	_beacon_pivot = Node3D.new()
	_beacon_pivot.name = "LighthouseBeaconPivot"
	add_child(_beacon_pivot)
	var beam := MeshInstance3D.new()
	beam.name = "LighthouseBeam"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 8500.0
	mesh.bottom_radius = 1100.0
	mesh.height = 100000.0
	mesh.radial_segments = 24
	beam.mesh = mesh
	beam.position.z = -50000.0
	beam.rotation.x = -PI * 0.5
	var mat := ShaderMaterial.new()
	mat.shader = ShoreResourceCatalog.get_resource(BEAM_SHADER_PATH) as Shader
	mat.set_shader_parameter("beam_length", 100000.0)
	mat.set_shader_parameter("beam_radius", 8500.0)
	mat.set_shader_parameter("beam_source_radius", 1100.0)
	mat.set_shader_parameter("beam_opacity", 0.30)
	beam.material_override = mat
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beacon_pivot.add_child(beam)


func _process(delta: float) -> void:
	_timer += delta
	if _beacon_pivot == null:
		return
	_beacon_pivot.position = _curve_point(CROWN_T)
	var color := Color("eee1b6").lerp(Color("b92318"), smoothstep(0.25, 0.9, _watch_influence))
	var beam := _beacon_pivot.get_node("LighthouseBeam") as MeshInstance3D
	(beam.material_override as ShaderMaterial).set_shader_parameter("beam_color", Vector3(color.r, color.g, color.b))
	var sweep := Vector3(cos(_timer * TAU / 28.0), -0.10, sin(_timer * TAU / 28.0)).normalized()
	var observing := (_watcher_position - _beacon_pivot.position).normalized()
	observing = observing.rotated(Vector3.UP,sin(_timer*TAU/21.0)*0.65)
	var direction := sweep.lerp(observing, smoothstep(0.3, 0.95, _watch_influence)).normalized()
	_beacon_pivot.look_at(_beacon_pivot.position + direction, Vector3.FORWARD if absf(direction.y) > 0.98 else Vector3.UP)
