class_name ShoreLighthouse
extends Node3D

## Authored rigid observer. Nominal pose is compressed once at the render root;
## mesh transforms, WatchOrigin, shader positions and CPU culling then agree.
const ISLAND_POSITION := Vector3(-203500.0, -90.0, 166500.0)
const ISLAND_HEIGHT := 0.0
const TOWER_HEIGHT := 286000.0 # Legacy axial coordinate used by callers/paint.
const RADIUS_SCALE := 34.2
const CROWN_ROOT := 0.87
const CROWN_T := 0.917 # Actual midpoint of the lantern room, not the roof.
const LANDMARK_RENDER_SCALE := 0.015
const MONOLITH_SHADER_PATH := "res://shaders/environment/lighthouse_monolith.gdshader"
const BEAM_SHADER_PATH := "res://shaders/effects/lighthouse_beam.gdshader"

# Independent authoring controls. Extending the spine's reach is necessary to
# articulate over a landmark 263 km away without translating the upper body.
@export var foundation_height := 45760.0
@export var spine_length := 140000.0 # Two equal rigid links; law-of-cosines pose.
@export var neck_length := 30000.0
@export var body_radius_scale := 34.2
@export var lantern_radius_scale := 34.2
@export var lantern_axial_scale := 286000.0 * ShoreExperience.CROWN_STRETCH
@export var landmark_position := ISLAND_POSITION
@export var render_scale := LANDMARK_RENDER_SCALE
@export var apparent_scale := 1.0 # Magnifies geometry at fixed fictional distance.
# Authored full-watch reach and finale altitude, independent of crown dimensions.
@export var watch_reach := 0.68
@export var watch_altitude := 150000.0
@export var finale_altitude := 60000.0

var _watch_influence := 0.0
var _watcher_position := Vector3.ZERO
var _influence := 0.0
var _timer := 0.0
var _monolith_materials: Array[ShaderMaterial] = []
var _rig: Node3D
var _shoulder: Node3D
var _elbow: Node3D
var _neck: Node3D
var _head: Node3D
var _watch_origin: Marker3D
var _beacon_pivot: Node3D
var acquisition := 0.0
var finale_pressure := 0.0
var persistent_red := false
var _contact_light: SpotLight3D
var _aftermath: Node3D
var _shoulder_pose := Transform3D.IDENTITY
var _elbow_pose := Transform3D.IDENTITY
var _neck_pose := Transform3D.IDENTITY
var _head_pose := Transform3D.IDENTITY

func build() -> void:
	name = "LighthouseLandmark"
	# Evaluate after the progression director has supplied this frame's eye.
	process_priority = 10
	_rig = _joint(self, "ColossalLighthouseTower")
	var stone := _material(Color("535755"), 0.0)
	stone.set_shader_parameter("paint_bands", true)
	var iron := _material(Color("0c1518"), 0.0)
	var lamp := _material(Color("d8cda6"), 0.65)
	_segment(_rig, "LowerMasonry", 0, foundation_height, 1600, 1200, stone, 1, Vector2.ZERO, true, body_radius_scale, 1)
	_shoulder = _joint(_rig, "Shoulder")
	_segment(_shoulder, "LowerSpine", 0, spine_length, 1200, 820, stone, 1, Vector2.ZERO, true, body_radius_scale, 1)
	_socket(_shoulder, "ShoulderSocket", 1200 * body_radius_scale, iron)
	_elbow = _joint(_shoulder, "Elbow")
	_segment(_elbow, "UpperSpine", 0, spine_length, 820, 600, stone, 1, Vector2.ZERO, true, body_radius_scale, 1)
	_socket(_elbow, "ElbowSocket", 820 * body_radius_scale, iron)
	_neck = _joint(_elbow, "Neck")
	_socket(_neck, "NeckSocket", 600 * body_radius_scale, iron)
	_segment(_neck, "NeckStem", 0, neck_length, 350, 300, iron, 1, Vector2.ZERO, true, body_radius_scale, 1)
	_head = _joint(_neck, "LanternHead")
	# Crown geometry is baked once in its own local coordinates, including the
	# established axial stretch. No animated/nonuniform scale enters the head.
	_segment(_head, "GalleryCorbel", -0.02, 0, 600, 930, stone, 1, Vector2.ZERO, true, lantern_radius_scale, lantern_axial_scale)
	_segment(_head, "GalleryDeck", 0, 0.007, 950, 950, iron, 1, Vector2.ZERO, true, lantern_radius_scale, lantern_axial_scale)
	_segment(_head, "LanternRoom", 0.007, 0.087, 730, 730, lamp, 1, Vector2.ZERO, true, lantern_radius_scale, lantern_axial_scale)
	_segment(_head, "LanternRoof", 0.087, 0.111, 780, 75, iron, 1, Vector2.ZERO, true, lantern_radius_scale, lantern_axial_scale)
	_segment(_head, "RoofSpire", 0.111, 0.126, 50, 3, iron, 1, Vector2.ZERO, true, lantern_radius_scale, lantern_axial_scale)
	_segment(_head, "GalleryHandrail", 0.020, 0.022, 936, 936, iron, 1, Vector2.ZERO, false, lantern_radius_scale, lantern_axial_scale)
	for i in 32:
		var angle := TAU * float(i) / 32.0
		_segment(_head, "GalleryBaluster_%d" % i, 0.007, 0.021, 9, 9, iron, 1, Vector2(cos(angle), sin(angle)) * 930, true, lantern_radius_scale, lantern_axial_scale)
	for i in 12:
		var angle := TAU * float(i) / 12.0
		_segment(_head, "LanternMullion_%d" % i, 0.007, 0.087, 22, 22, iron, 1, Vector2(cos(angle), sin(angle)) * 740, true, lantern_radius_scale, lantern_axial_scale)
	_batch_head()
	_watch_origin = Marker3D.new()
	_watch_origin.name = "WatchOrigin"
	_watch_origin.position.y = (CROWN_T - CROWN_ROOT) * lantern_axial_scale
	_head.add_child(_watch_origin)
	_build_beacon()
	_build_reef()
	_aftermath = preload("res://src/world/horizon_lighthouses.gd").new()
	add_child(_aftermath)
	_sync_pose()

func _joint(parent: Node3D, label: String) -> Node3D:
	var joint := Node3D.new()
	joint.name = label
	parent.add_child(joint)
	return joint

func _socket(parent: Node3D, label: String, radius: float, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 32
	mesh.rings = 12
	var instance := ShoreGeometry.add_static_mesh(parent, label, mesh, material, false)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _batch_head() -> void:
	for material in _monolith_materials:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var first: MeshInstance3D
		for node in _head.get_children():
			if node is MeshInstance3D and node.material_override == material and not node.mesh is SphereMesh:
				st.append_from(node.mesh, 0, node.transform)
				if first == null: first = node
				else:
					_head.remove_child(node)
					node.free()
		if first != null: first.mesh = st.commit()

func _material(color: Color, emission: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(MONOLITH_SHADER_PATH) as Shader
	material.set_shader_parameter("base_color", Vector3(color.r, color.g, color.b))
	material.set_shader_parameter("emission_strength", emission)
	material.set_shader_parameter("tower_height", TOWER_HEIGHT)
	_monolith_materials.append(material)
	return material

func _segment(parent: Node3D, label: String, start: float, finish: float, r0: float, r1: float, material: Material, rings: int, radial_offset := Vector2.ZERO, capped := true, radius_scale := RADIUS_SCALE, axial_scale := TOWER_HEIGHT) -> void:
	r0 *= radius_scale
	r1 *= radius_scale
	radial_offset *= radius_scale
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 32 if radial_offset == Vector2.ZERO else 6
	for ring in rings:
		var t0 := float(ring) / rings
		var t1 := float(ring + 1) / rings
		for side in sides:
			var a0 := TAU * float(side) / sides
			var a1 := TAU * float(side + 1) / sides
			var a := Vector3(cos(a0) * lerpf(r0, r1, t0) + radial_offset.x, lerpf(start, finish, t0) * axial_scale, sin(a0) * lerpf(r0, r1, t0) + radial_offset.y)
			var b := Vector3(cos(a1) * lerpf(r0, r1, t0) + radial_offset.x, a.y, sin(a1) * lerpf(r0, r1, t0) + radial_offset.y)
			var c := Vector3(cos(a0) * lerpf(r0, r1, t1) + radial_offset.x, lerpf(start, finish, t1) * axial_scale, sin(a0) * lerpf(r0, r1, t1) + radial_offset.y)
			var d := Vector3(cos(a1) * lerpf(r0, r1, t1) + radial_offset.x, c.y, sin(a1) * lerpf(r0, r1, t1) + radial_offset.y)
			ShoreGeometry.add_triangle(st, a, c, b)
			ShoreGeometry.add_triangle(st, b, c, d)
			if ring == 0 and capped:
				ShoreGeometry.add_triangle(st, Vector3(radial_offset.x, a.y, radial_offset.y), a, b)
			if ring == rings - 1 and capped:
				ShoreGeometry.add_triangle(st, Vector3(radial_offset.x, c.y, radial_offset.y), d, c)
	st.generate_normals()
	var instance := ShoreGeometry.add_static_mesh(parent, label, st.commit(), material, false)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)

func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	acquisition = smoothstep(0.48, 0.65, influence)
	_watch_influence = smoothstep(0.72, 1.0, influence)
	_watcher_position = watcher_position
	_sync_pose()

func _sync_pose() -> void:
	var toward := Vector3(_watcher_position.x - landmark_position.x, 0, _watcher_position.z - landmark_position.z).normalized()
	if toward.length_squared() < 0.5: toward = Vector3.FORWARD
	var shoulder := Vector3.UP * foundation_height
	var watch_tip := toward * Vector2(_watcher_position.x-landmark_position.x, _watcher_position.z-landmark_position.z).length() * watch_reach / apparent_scale
	watch_tip.y = watch_altitude
	# Stage the OPTICAL center over the shaft, then solve the wrist offset.
	# Only joint angles change; no upper-body translation or crown deformation.
	var destination := _watcher_position + (Vector3(0, _watcher_position.y, 196) - _watcher_position) / render_scale - landmark_position
	destination /= apparent_scale
	destination.y = finale_altitude
	var optical_height := neck_length + (CROWN_T - CROWN_ROOT) * lantern_axial_scale
	var final_aim := Basis.looking_at(((_watcher_position-landmark_position)/apparent_scale-destination).normalized(), toward)
	destination -= final_aim.y * optical_height
	var target := watch_tip.lerp(destination, smoothstep(0.3, 1.0, finale_pressure)) - shoulder
	var bend_toward := Vector3(target.x, 0, target.z).normalized()
	var axis := Vector3.UP.cross(bend_toward)
	var horizontal := Vector2(target.x, target.z).length()
	var reach := minf(Vector2(horizontal, target.y).length(), 2.0 * spine_length)
	var theta := atan2(horizontal, target.y)
	var half_elbow := acos(clampf(reach / (2.0 * spine_length), 0.0, 1.0))
	var lower_basis := Basis(axis, (theta - half_elbow) * _watch_influence)
	var upper_basis := Basis(axis, (theta + half_elbow) * _watch_influence)
	_shoulder_pose = Transform3D(lower_basis, shoulder)
	_elbow_pose = Transform3D(upper_basis, shoulder + lower_basis.y * spine_length)
	var neck := _elbow_pose.origin + upper_basis.y * spine_length
	var to_eye := (_watcher_position - landmark_position) / apparent_scale - neck
	# Aim from an optical point above the wrist. Solving the offset analytically
	# avoids either detaching the neck or aiming the beam from the roof tip.
	var aim := Basis.looking_at(to_eye.normalized(), toward)
	aim = aim * Basis(Vector3.RIGHT, -asin(clampf(optical_height / maxf(to_eye.length(), optical_height), 0.0, 1.0)))
	var sweep := Vector3(cos(_timer * TAU / 28.0), -0.10, sin(_timer * TAU / 28.0)).normalized()
	var head_basis := Basis.looking_at(sweep, Vector3.UP).slerp(aim, acquisition).orthonormalized()
	_neck_pose = Transform3D(head_basis, neck)
	_head_pose = Transform3D(head_basis, neck+head_basis.y*neck_length)
	if _rig == null: return
	var camera := get_viewport().get_camera_3d() if is_inside_tree() else null
	var render_eye: Vector3 = camera.global_position if camera != null else _watcher_position
	_rig.transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * render_scale * apparent_scale), render_eye + (landmark_position - render_eye) * render_scale)
	_shoulder.transform = _shoulder_pose
	_elbow.transform = _shoulder_pose.affine_inverse() * _elbow_pose
	_neck.transform = _elbow_pose.affine_inverse() * _neck_pose
	_head.position = Vector3.UP*neck_length
	for material in _monolith_materials:
		material.set_shader_parameter("render_eye", render_eye)
		material.set_shader_parameter("render_scale", render_scale)
		material.set_shader_parameter("red_attention", maxf(acquisition, 1.0 if persistent_red else 0.0))

func _curve_point(t: float) -> Vector3:
	# Retain the existing nominal-coordinate sampling interface for camera/audio
	# callers. It now samples rigid links; the shader does no independent pose.
	if t >= CROWN_ROOT:
		return landmark_position + (_head_pose * Vector3(0, (t-CROWN_ROOT)*lantern_axial_scale, 0)) * apparent_scale
	var distance_up := t / CROWN_ROOT * (foundation_height + 2.0*spine_length)
	if distance_up <= foundation_height: return landmark_position + Vector3.UP*distance_up*apparent_scale
	if distance_up <= foundation_height + spine_length:
		return landmark_position + (_shoulder_pose * Vector3(0, distance_up-foundation_height, 0))*apparent_scale
	return landmark_position + (_elbow_pose * Vector3(0, distance_up-foundation_height-spine_length, 0))*apparent_scale

func get_landmark_target() -> Vector3:
	return _curve_point(lerpf(0.43, CROWN_T, _watch_influence))

func get_watch_angle_degrees() -> float:
	return rad_to_deg(acos(clampf(_head_pose.basis.y.dot(Vector3.UP), -1.0, 1.0)))

func _build_beacon() -> void:
	_beacon_pivot = _joint(_watch_origin, "LighthouseBeaconPivot")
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
	_contact_light = SpotLight3D.new()
	_contact_light.name = "BeaconSurfaceLight"
	_contact_light.spot_range = 160.0
	_contact_light.spot_angle = 38.0
	_contact_light.spot_attenuation = 0.55
	_contact_light.shadow_enabled = true
	_contact_light.light_energy = 0.0
	add_child(_contact_light)

func _process(delta: float) -> void:
	_timer += delta
	if _aftermath != null: _aftermath.revealed = persistent_red
	if _beacon_pivot == null: return
	_sync_pose()
	var red := maxf(acquisition, 1.0 if persistent_red else 0.0)
	var color := Color("eee1b6").lerp(Color("d3291c"), red)
	var beam := _beacon_pivot.get_node("LighthouseBeam") as MeshInstance3D
	(beam.material_override as ShaderMaterial).set_shader_parameter("beam_color", Vector3(color.r, color.g, color.b))
	var observing := (_watcher_position - _curve_point(CROWN_T)).normalized()
	_contact_light.position = _watcher_position - observing*65.0
	_contact_light.look_at(_watcher_position, Vector3.FORWARD if absf(observing.y)>0.98 else Vector3.UP)
	_contact_light.light_color = color
	_contact_light.light_energy = acquisition*(1.25+finale_pressure*3.5)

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
	var reef := ShoreGeometry.add_static_mesh(_rig,"WaveBrokenReef",st.commit(),mat,false)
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
