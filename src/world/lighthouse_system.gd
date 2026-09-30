class_name ShoreLighthouse
extends Node3D

## Bounded render scale. A continuous curve carries the crown and cross-sections.
const ISLAND_POSITION := Vector3(-203500.0, -90.0, 166500.0)
const ISLAND_HEIGHT := 0.0
const TOWER_HEIGHT := 286000.0
const RADIUS_SCALE := 34.2
const MAX_BEND_RADIANS := 150.0 * PI / 180.0
const BEND_START := 0.16
const CROWN_ROOT := 0.87
const WATCH_START_INFLUENCE := 0.62
const CROWN_T := 0.916
const LANDMARK_RENDER_SCALE := 0.015
const MONOLITH_SHADER_PATH := "res://shaders/environment/lighthouse_monolith.gdshader"
const BEAM_SHADER_PATH := "res://shaders/effects/lighthouse_beam.gdshader"

var _watch_influence := 0.0
var _watcher_position := Vector3.ZERO
var _influence := 0.0
var _timer := 0.0
var _monolith_materials: Array[ShaderMaterial] = []
var _beacon_pivot: Node3D
var acquisition := 0.0
var finale_pressure := 0.0
var persistent_red := false
var _contact_light: SpotLight3D
var _aftermath: Node3D


func build() -> void:
	name = "LighthouseLandmark"
	var tower := Node3D.new()
	tower.name = "ColossalLighthouseTower"
	add_child(tower)
	var stone := _material(Color("535755"), 0.0)
	stone.set_shader_parameter("paint_bands", true)
	var iron := _material(Color("0c1518"), 0.0)
	var roof := _material(Color("0c1518"), 0.0)
	roof.set_shader_parameter("roof_optic",true)
	var lamp := _material(Color("d8cda6"), 0.65)
	_segment(tower, "LowerMasonry", 0.0, 0.87, 1600.0, 600.0, stone, 128)
	_segment(tower, "GalleryCorbel", 0.85, 0.87, 600.0, 930.0, stone, 4)
	_segment(tower, "GalleryDeck", 0.87, 0.877, 950.0, 950.0, iron, 1)
	_segment(tower, "LanternRoom", 0.877, 0.957, 730.0, 730.0, lamp, 1)
	_segment(tower, "LanternRoof", 0.957, 0.981, 780.0, 75.0, roof, 1)
	_segment(tower, "RoofSpire", 0.981, 0.996, 50.0, 3.0, iron, 1)
	_segment(tower, "GalleryHandrail", 0.890, 0.892, 936.0, 936.0, iron, 1,Vector2.ZERO,false)
	for i in 32:
		var angle := TAU * float(i) / 32.0
		_segment(tower,"GalleryBaluster_%d"%i,0.877,0.891,9.0,9.0,iron,1,Vector2(cos(angle),sin(angle))*930.0)
	for i in 12:
		var angle := TAU * float(i) / 12.0
		_segment(tower, "LanternMullion_%d" % i, 0.877, 0.957, 22.0, 22.0, iron, 1, Vector2(cos(angle), sin(angle)) * 740.0)
	_batch_tower(tower)
	_build_beacon()
	_build_reef()
	_aftermath=preload("res://src/world/horizon_lighthouses.gd").new()
	add_child(_aftermath)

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
	material.set_shader_parameter("bend_start", BEND_START)
	material.set_shader_parameter("crown_root", CROWN_ROOT)
	material.set_shader_parameter("crown_stretch",ShoreExperience.CROWN_STRETCH)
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
	# Every point lies within one tower length plus its largest cross-section
	# of the foundation, for all bend angles and watcher azimuths.
	var extent := TOWER_HEIGHT + 1600.0 * RADIUS_SCALE
	instance.custom_aabb = AABB(ISLAND_POSITION-Vector3.ONE*extent,Vector3.ONE*extent*2.0)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)


func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	acquisition = smoothstep(0.48,0.65,influence)
	_watch_influence = smoothstep(0.72, 1.0, influence)
	_watcher_position = watcher_position
	_sync_materials()

func _sync_materials() -> void:
	var shift := _crown_shift()
	for material in _monolith_materials:
		material.set_shader_parameter("watch", _watch_influence)
		material.set_shader_parameter("watcher", _watcher_position)
		material.set_shader_parameter("finale_pressure",finale_pressure)
		material.set_shader_parameter("red_attention",maxf(acquisition,1.0 if persistent_red else 0.0))
		material.set_shader_parameter("crown_shift",shift)


func _curve_point(t: float) -> Vector3:
	return _unshifted_curve_point(t)+_crown_shift()*smoothstep(BEND_START,CROWN_ROOT,t)


func _crown_shift() -> Vector3:
	# Bring the rigid lantern across the visible shaft opening as the water rises.
	# Undo render compression for the destination, so local walls cannot hide it.
	var destination := _watcher_position+(Vector3(0,_watcher_position.y,196)-_watcher_position)/LANDMARK_RENDER_SCALE
	var shift := destination-_unshifted_curve_point(CROWN_T)
	# The final approach is a lowering motion, not an inversion that presents
	# only the roof to the player and makes the lantern appear flat again.
	shift.y=-TOWER_HEIGHT*0.16
	return shift*smoothstep(0.25,1.0,finale_pressure)*_watch_influence


func _unshifted_curve_point(t: float) -> Vector3:
	# Straight lower tower, then a constant-length arc through the upper half.
	# The broad radius carries a downward-facing rigid crown without folding.
	var bend := _watch_influence * MAX_BEND_RADIANS
	var s := clampf(t - BEND_START, 0.0, CROWN_ROOT - BEND_START)
	var toward := Vector3(_watcher_position.x-ISLAND_POSITION.x, 0, _watcher_position.z-ISLAND_POSITION.z).normalized()
	var angle := bend * s / (CROWN_ROOT - BEND_START)
	var center := ISLAND_POSITION + Vector3.UP * minf(t, CROWN_ROOT) * TOWER_HEIGHT
	if bend > 0.0001:
		var radius := TOWER_HEIGHT * (CROWN_ROOT - BEND_START) / bend
		center = ISLAND_POSITION + Vector3.UP * minf(t, BEND_START) * TOWER_HEIGHT
		center += Vector3.UP * radius * sin(angle) + toward * radius * (1.0-cos(angle))
	var tangent := Vector3.UP * cos(angle) + toward * sin(angle)
	return center + tangent * maxf(0.0, t-CROWN_ROOT) * TOWER_HEIGHT * ShoreExperience.CROWN_STRETCH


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
	mesh.top_radius = 22000.0
	mesh.bottom_radius = 2400.0
	mesh.height = 380000.0
	mesh.radial_segments = 24
	beam.mesh = mesh
	beam.position.z = -190000.0
	beam.rotation.x = -PI * 0.5
	var mat := ShaderMaterial.new()
	mat.shader = ShoreResourceCatalog.get_resource(BEAM_SHADER_PATH) as Shader
	mat.set_shader_parameter("beam_length", 380000.0)
	mat.set_shader_parameter("beam_radius", 22000.0)
	mat.set_shader_parameter("beam_source_radius", 2400.0)
	mat.set_shader_parameter("beam_opacity", 0.30)
	beam.material_override = mat
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_beacon_pivot.add_child(beam)
	# Local lighting represents the same distant beam without a kilometre-scale
	# shadow map. Its direction follows the physical crown, not the camera gaze.
	_contact_light=SpotLight3D.new()
	_contact_light.name="BeaconSurfaceLight"
	_contact_light.spot_range=160.0
	_contact_light.spot_angle=38.0
	_contact_light.spot_attenuation=0.55
	_contact_light.shadow_enabled=true
	_contact_light.light_energy=0.0
	add_child(_contact_light)


func _process(delta: float) -> void:
	_timer += delta
	if _aftermath!=null: _aftermath.revealed=persistent_red
	if _beacon_pivot == null:
		return
	_beacon_pivot.position = _curve_point(CROWN_T)
	_sync_materials()
	var red := maxf(acquisition,1.0 if persistent_red else 0.0)
	var color := Color("eee1b6").lerp(Color("d3291c"), red)
	var beam := _beacon_pivot.get_node("LighthouseBeam") as MeshInstance3D
	(beam.material_override as ShaderMaterial).set_shader_parameter("beam_color", Vector3(color.r, color.g, color.b))
	var sweep := Vector3(cos(_timer * TAU / 28.0), -0.10, sin(_timer * TAU / 28.0)).normalized()
	var observing := (_watcher_position - _beacon_pivot.position).normalized()
	var direction := sweep.lerp(observing, acquisition).normalized()
	_beacon_pivot.look_at(_beacon_pivot.position + direction*1000.0, Vector3.FORWARD if absf(direction.y) > 0.98 else Vector3.UP)
	_contact_light.position=_watcher_position-observing*65.0
	_contact_light.look_at(_watcher_position,Vector3.FORWARD if absf(observing.y)>0.98 else Vector3.UP)
	_contact_light.light_color=color
	_contact_light.light_energy=acquisition*(1.25+finale_pressure*3.5)

func _build_reef() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in 3:
		for i in 64:
			var a := _reef_point(ring,i*TAU/64.0)
			var b := _reef_point(ring,(i+1)*TAU/64.0)
			var c := _reef_point(ring+1,i*TAU/64.0)
			var d := _reef_point(ring+1,(i+1)*TAU/64.0)
			ShoreGeometry.add_triangle(st,a,c,b); ShoreGeometry.add_triangle(st,b,c,d)
	st.generate_normals()
	var mat := _material(Color("273532"),0.0)
	mat.set_shader_parameter("reef",true)
	var reef := ShoreGeometry.add_static_mesh(self,"WaveBrokenReef",st.commit(),mat,false)
	reef.custom_aabb=AABB(ISLAND_POSITION-Vector3(140000,2000,140000),Vector3(280000,12000,280000))
	reef.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _reef_point(ring: int,angle: float) -> Vector3:
	var radii := [41000.0,61000.0,87000.0,125000.0]
	var heights := [1900.0,2900.0,180.0,-850.0]
	var rough := sin(angle*7.0)*0.08+sin(angle*13.0+0.7)*0.045
	# Three drowned fissures repeat the fork and the basin's branching channels.
	var fissure := pow(1.0-absf(sin(angle*1.5+0.3)),12.0)
	var r: float=radii[ring]*(1.0+rough-fissure*0.10*float(ring)/3.0)
	var cut: float=[0.0,500.0,900.0,0.0][ring]
	return Vector3(cos(angle)*r,heights[ring]*(0.75+0.25*sin(angle*9.0))-fissure*cut,sin(angle)*r)
