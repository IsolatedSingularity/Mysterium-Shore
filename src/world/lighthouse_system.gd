class_name ShoreLighthouse
extends Node3D

## Authored rigid observer. Nominal pose is compressed once at the render root;
## mesh transforms, WatchOrigin, shader positions and CPU culling then agree.
const ISLAND_POSITION := Vector3(-487599.0, -90.0, 398937.0)
const ISLAND_HEIGHT := 0.0
const TOWER_HEIGHT := 286000.0 # Legacy axial coordinate used by callers/paint.
const RADIUS_SCALE := 34.2
const CROWN_ROOT := 0.87
const CROWN_T := 0.917 # Actual midpoint of the lantern room, not the roof.
const LANDMARK_RENDER_SCALE := 0.003
const MONOLITH_SHADER_PATH := "res://shaders/environment/lighthouse_monolith.gdshader"
const BEAM_SHADER_PATH := "res://shaders/effects/lighthouse_beam.gdshader"

# Independent dimensions and a fixed offshore base. The 630 km placement
# keeps the extreme foundation outside the playable island.
@export var foundation_height := 45760.0
@export var foundation_radius := 29000.0
const SPINE_SECTIONS := 8
const MAX_SPINE_JOINT := 22.0 * PI / 180.0
const MIN_SPINE_TILT := -12.0 * PI / 180.0
const MAX_SPINE_TILT := 170.0 * PI / 180.0
@export var spine_length := 32000.0 # Fixed length of each rigid masonry drum.
@export var neck_length := 30000.0
@export var body_radius_scale := 16.4
@export var lantern_radius_scale := 26.0
@export var lantern_axial_scale := 320000.0
@export var landmark_position := ISLAND_POSITION
@export var render_scale := LANDMARK_RENDER_SCALE
@export var apparent_scale := 14.0 # Magnifies geometry at fixed fictional distance.
# Canonical island attention space, in player metres. This virtual observer is
# deliberately independent of the distant fictional base and either visual scale.
const ATTENTION_ORIGIN := Vector3(-240.0, 160.0, 340.0)
const MAX_NECK_JOINT := 6.0 * PI / 180.0
# Authored bearing into the opening as seen from the eastern ritual causeway.
const FINALE_BEARING := Vector3(-0.96,0.0,-0.28)
const BEAM_LENGTH := 500000.0
const BEAM_RADIUS := 60000.0
const BEAM_SOURCE_RADIUS := 2400.0
var rig_to_world := Transform3D.IDENTITY
var rig_to_render := Transform3D.IDENTITY

var _watch_influence := 0.0
var _watcher_position := Vector3.ZERO
var _influence := 0.0
var _timer := 0.0
var _monolith_materials: Array[ShaderMaterial] = []
var _rig: Node3D
var _reef_root: Node3D
var _spine: Array[Node3D] = []
var _spine_poses: Array[Transform3D] = []
var _spine_angles: Array[float] = []
var _neck: Node3D
var _head: Node3D
var _watch_origin: Marker3D
var _beacon_pivot: Node3D
var acquisition := 0.0
var finale_pressure := 0.0
var persistent_red := false
var _contact_light: SpotLight3D
var _aftermath: Node3D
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
	_segment(_rig, "LowerMasonry", 0, foundation_height, foundation_radius, 1200*body_radius_scale, stone, 1, Vector2.ZERO, false, 1, 1)
	for i in SPINE_SECTIONS:
		var joint := _joint(_rig, "SpineJoint%d" % i)
		var r0 := lerpf(1200, 600, float(i)/SPINE_SECTIONS)
		var r1 := lerpf(1200, 600, float(i+1)/SPINE_SECTIONS)
		var paint_offset := foundation_height + i*spine_length
		# Open ends sit inside same-stone rounded joints. No facing cap pair,
		# black elbow disc or independent shader deformation at the bend.
		# Recess the cover 2% so its equator cannot z-fight the straight shell.
		_segment(joint, "SpineSection%d" % i, 0, spine_length, r0, r1, stone, 1, Vector2.ZERO, false, body_radius_scale, 1, paint_offset)
		_socket(joint, "SpineSocket%d" % i, r0*body_radius_scale*0.98, stone, paint_offset)
		_spine.append(joint)
	_neck = _joint(_rig, "Neck")
	_socket(_neck, "NeckSocket", 600 * body_radius_scale * 0.98, stone, foundation_height+SPINE_SECTIONS*spine_length)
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

func _socket(parent: Node3D, label: String, radius: float, material: Material, paint_offset := 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 32
	mesh.rings = 12
	var arrays := mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var uv: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	for i in vertices.size(): uv[i] = Vector2(vertices[i].x, vertices[i].y+paint_offset)
	arrays[Mesh.ARRAY_TEX_UV] = uv
	var painted_mesh := ArrayMesh.new()
	painted_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var instance := ShoreGeometry.add_static_mesh(parent, label, painted_mesh, material, false)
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

func _segment(parent: Node3D, label: String, start: float, finish: float, r0: float, r1: float, material: Material, rings: int, radial_offset := Vector2.ZERO, capped := true, radius_scale := RADIUS_SCALE, axial_scale := TOWER_HEIGHT, paint_offset := 0.0) -> void:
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
			_paint_triangle(st, a, c, b, paint_offset)
			_paint_triangle(st, b, c, d, paint_offset)
			if ring == 0 and capped:
				_paint_triangle(st, Vector3(radial_offset.x, a.y, radial_offset.y), a, b, paint_offset)
			if ring == rings - 1 and capped:
				_paint_triangle(st, Vector3(radial_offset.x, c.y, radial_offset.y), d, c, paint_offset)
	st.generate_normals()
	var instance := ShoreGeometry.add_static_mesh(parent, label, st.commit(), material, false)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _paint_triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, offset: float) -> void:
	for vertex in [a, b, c]:
		st.set_uv(Vector2(vertex.x, vertex.y+offset))
		st.add_vertex(vertex)

func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)

func update_abyss_watch(influence: float, watcher_position: Vector3) -> void:
	# One C2-continuous motion envelope; no separate head/body stages.
	acquisition = _ease(clampf((influence-0.35)/0.65,0.0,1.0))
	_watch_influence = acquisition
	_watcher_position = watcher_position
	_sync_pose()

static func _ease(t:float)->float:
	return t*t*t*(t*(t*6.0-15.0)+10.0)

func _sync_pose() -> void:
	var attention := _watcher_position-ATTENTION_ORIGIN
	var toward := Vector3(attention.x,0,attention.z).normalized()
	if toward.length_squared()<0.5:toward=Vector3.FORWARD
	var depression := atan2(-attention.y,maxf(Vector2(attention.x,attention.z).length(),1.0))
	var pressure := _ease(clampf(finale_pressure,0,1))
	# Staging biases the bend plane, but retains 30% live bearing at full pressure.
	var bend_bearing:=toward.slerp(FINALE_BEARING.normalized(),pressure*0.7)
	var axis := Vector3.UP.cross(bend_bearing)
	var tip_angle := clampf(depression*0.65+deg_to_rad(8.0),deg_to_rad(12.0),deg_to_rad(44.0))+pressure*deg_to_rad(62.0)
	_spine_poses.clear()
	_spine_angles.clear()
	var neck := Vector3.UP*foundation_height
	for i in SPINE_SECTIONS:
		var weight := lerpf(0.0,1.0,float(i)/(SPINE_SECTIONS-1))
		var angle := tip_angle*weight*acquisition
		var frame := Basis(axis,angle)*Basis.looking_at(bend_bearing,Vector3.UP)
		_spine_poses.append(Transform3D(frame,neck))
		_spine_angles.append(angle)
		neck += frame.y*spine_length
	# The neck inherits the upper tangent, with only a restrained relative nod.
	# Crown yaw uses the same bend plane; the independent gimbal owns exact aim.
	var nod := clampf(depression-tip_angle,-MAX_NECK_JOINT,MAX_NECK_JOINT)*acquisition
	var head_basis := Basis(axis,_spine_angles[-1]+nod)*Basis.looking_at(bend_bearing,Vector3.UP)
	_neck_pose=Transform3D(head_basis,neck)
	_head_pose=Transform3D(head_basis,neck+head_basis.y*neck_length)
	if _rig==null:return
	var camera:=get_viewport().get_camera_3d() if is_inside_tree() else null
	var render_eye:Vector3=camera.global_position if camera!=null else _watcher_position
	# Exactly one affine chain: local rig -> fictional world -> compressed
	# render world. Magnification never feeds back into the authored pose.
	rig_to_world=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*apparent_scale),landmark_position)
	var world_to_render:=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*render_scale),render_eye*(1.0-render_scale))
	rig_to_render=world_to_render*rig_to_world
	_rig.transform=rig_to_render
	if _reef_root!=null:_reef_root.transform=world_to_render*Transform3D(Basis.IDENTITY,landmark_position)
	for i in _spine.size():_spine[i].transform=_spine_poses[i]
	_neck.transform=_neck_pose
	_head.position=Vector3.UP*neck_length
	# Exact fine tracking is solved in render/player space at WatchOrigin.
	var target_ray:=(_watcher_position-_watch_origin.global_position).normalized()
	var sweep:=Vector3(cos(_timer*TAU/28.0),-0.10,sin(_timer*TAU/28.0)).normalized()
	# Interpolate the ray, not complete frames: changing an up reference near
	# vertical must not kick the beam sideways during partial acquisition.
	var optical_direction:=sweep.slerp(target_ray,acquisition).normalized()
	var optical_basis:=Basis.looking_at(optical_direction,Vector3.FORWARD if absf(optical_direction.y)>0.98 else Vector3.UP)
	_beacon_pivot.basis=_watch_origin.global_basis.orthonormalized().inverse()*optical_basis
	var red:=maxf(acquisition,1.0 if persistent_red else 0.0)
	var color:=Color("eee1b6").lerp(Color("ef3420"),red).lerp(Color("e00803"),pressure)
	for material in _monolith_materials:
		material.set_shader_parameter("render_eye",render_eye)
		material.set_shader_parameter("render_scale",render_scale)
		material.set_shader_parameter("attention_color",Vector3(color.r,color.g,color.b))
		material.set_shader_parameter("red_attention",red)
		material.set_shader_parameter("finale_pressure",pressure)
	var beam:=_beacon_pivot.get_node("LighthouseBeam") as MeshInstance3D
	var mat:=beam.material_override as ShaderMaterial
	mat.set_shader_parameter("beam_color",Vector3(color.r,color.g,color.b))
	mat.set_shader_parameter("volume_density",12.0+pressure*8.0)
	mat.set_shader_parameter("beam_energy",1.1+pressure*0.6)

func _curve_point(t: float) -> Vector3:
	# Retain the existing nominal-coordinate sampling interface for camera/audio
	# callers. It now samples rigid links; the shader does no independent pose.
	if t >= CROWN_ROOT:
		return rig_to_world * (_head_pose * Vector3(0, (t-CROWN_ROOT)*lantern_axial_scale, 0))
	var distance_up := t / CROWN_ROOT * (foundation_height + SPINE_SECTIONS*spine_length + neck_length)
	if distance_up <= foundation_height: return rig_to_world * (Vector3.UP*distance_up)
	var on_spine := distance_up-foundation_height
	if on_spine < SPINE_SECTIONS*spine_length:
		var index := mini(int(on_spine/spine_length), SPINE_SECTIONS-1)
		return rig_to_world * (_spine_poses[index]*Vector3(0,on_spine-index*spine_length,0))
	return rig_to_world * (_neck_pose*Vector3(0,on_spine-SPINE_SECTIONS*spine_length,0))

func get_landmark_target() -> Vector3:
	return _curve_point(lerpf(0.43, CROWN_T, _watch_influence))

func get_watch_angle_degrees() -> float:
	return rad_to_deg(acos(clampf(_head_pose.basis.y.dot(Vector3.UP), -1.0, 1.0)))

func _build_beacon() -> void:
	_beacon_pivot = _joint(_watch_origin, "LighthouseBeaconPivot")
	var beam := MeshInstance3D.new()
	beam.name = "LighthouseBeam"
	# Back faces of this bound dispatch one ray integral per covered pixel.
	# The box itself is never shaded as a luminous surface.
	var mesh := BoxMesh.new()
	mesh.size=Vector3(BEAM_RADIUS*2,BEAM_RADIUS*2,BEAM_LENGTH)
	beam.mesh=mesh
	beam.position.z=-BEAM_LENGTH*0.5
	var mat:=ShaderMaterial.new()
	mat.shader=ShoreResourceCatalog.get_resource(BEAM_SHADER_PATH) as Shader
	mat.set_shader_parameter("beam_length",BEAM_LENGTH)
	mat.set_shader_parameter("beam_radius",BEAM_RADIUS)
	mat.set_shader_parameter("beam_source_radius",BEAM_SOURCE_RADIUS)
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
	var pressure:=_ease(clampf(finale_pressure,0,1))
	var red:=maxf(acquisition,1.0 if persistent_red else 0.0)
	var color:=Color("eee1b6").lerp(Color("ef3420"),red).lerp(Color("e00803"),pressure)
	var observing:=(_watcher_position-_watch_origin.global_position).normalized()
	_contact_light.position=_watcher_position-observing*65.0
	_contact_light.look_at(_watcher_position,Vector3.FORWARD if absf(observing.y)>0.98 else Vector3.UP)
	_contact_light.light_color=color
	_contact_light.light_energy=acquisition*(1.25+pressure*3.5)

func _build_reef() -> void:
	# Coastal geology is not part of the magnified articulated structure.
	_reef_root=_joint(self,"LighthouseReef")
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
	var reef := ShoreGeometry.add_static_mesh(_reef_root,"WaveBrokenReef",st.commit(),mat,false)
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
