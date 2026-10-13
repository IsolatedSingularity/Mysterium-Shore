class_name ShoreLighthouse
extends Node3D

## Authored rigid observer. Nominal pose is compressed once at the render root;
## mesh transforms, WatchOrigin, shader positions and CPU culling then agree.
const ISLAND_POSITION := Vector3(-600000.0, -90.0, 398937.0)
const ISLAND_HEIGHT := 0.0
const TOWER_HEIGHT := 286000.0 # Legacy axial coordinate used by callers/paint.
const RADIUS_SCALE := 34.2
const CROWN_ROOT := 0.87
const CROWN_T := 0.917 # Actual midpoint of the lantern room, not the roof.
const LANDMARK_RENDER_SCALE := 0.003
const MONOLITH_SHADER_PATH := "res://shaders/environment/lighthouse_monolith.gdshader"
const AftermathAttention = preload("res://src/world/lighthouse_attention.gd")
const BEAM_SHADER_PATH := "res://shaders/effects/lighthouse_beam.gdshader"

# Independent dimensions and a lateral move from the recovered placement.
# Keep the recovered longitudinal Z; only X moves farther into the ocean,
# keeping the resting foundation outside the playable island.
@export var foundation_height := 45760.0
@export var foundation_radius := 28000.0
const SPINE_SECTIONS := 8
const MAX_SPINE_JOINT := 22.0 * PI / 180.0
const MIN_SPINE_TILT := -12.0 * PI / 180.0
const MAX_SPINE_TILT := 170.0 * PI / 180.0
@export var spine_length := 26000.0 # Absorbs the old narrow neck into the masonry.
@export var neck_length := 22000.0 # Full-width structural crown seat.
@export var body_radius_scale := 1.0
# Heavy single taper: retain the 28000 base and 15000 upper endpoint.
# Intermediate radii lie on their shared axial taper, broadening the old waist.
@export var lower_body_radii := Vector3(25655.7377,24323.7705,22991.8033)
@export var upper_body_radii := Vector2(21659.8361,15000)
@export var joint_axial_ratio := 0.70
@export var neck_radius := 15000.0
@export var gallery_radius := 18000.0
@export var corbel_height := 5720.0
@export var deck_height := 2002.0
@export var roof_radius_ratio := 1.07
@export var roof_height := 6864.0
@export var spire_height := 4290.0
@export var lantern_radius_scale := 20.52
@export var lantern_axial_scale := 286000.0
@export var landmark_position := ISLAND_POSITION
@export var render_scale := LANDMARK_RENDER_SCALE
@export var apparent_scale := 16.0 # Magnifies geometry at fixed fictional distance.
# Fixed authoring frame for the recovered E16 composition. Body and
# crown share this target; no second virtual observer can turn the body away.
const AUTHORING_MAGNIFICATION := 16.0
# An oblique structural bow keeps the immense upper mass beside the shaft's
# sightline. It follows live bearing at every phase, with no finale override.
const BOW_AZIMUTH := 52.0 * PI / 180.0
const MAX_NECK_JOINT := 12.0 * PI / 180.0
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
var persistent_red := false # Legacy completed flag also reveals the distant towers.
# Aftermath-only controls: degrees, no rebuild; clamps protect the accepted rig.
@export_range(55.0,85.0,1.0) var aftermath_slouch_degrees := 78.0
@export_range(0.0,6.0,0.1) var aftermath_impulse_degrees := 5.5
@export_range(0.0,8.0,0.1) var aftermath_head_recoil_degrees := 6.0
@export_range(4.0,8.0,0.1) var hydra_growth_seconds := 5.2
@export var aftermath_seed := 711
var aftermath_motion := preload("res://src/world/lighthouse_aftermath.gd").new()
var _contact_light: SpotLight3D
var _aftermath: Node3D
var _neck_pose := Transform3D.IDENTITY
var _head_pose := Transform3D.IDENTITY
var _approach_offset := Vector3.ZERO
var hydra: Node3D
var _lantern_interior: Node3D
var _aftermath_eye_ray := Vector3.ZERO
var _aftermath_eye_valid := false
var _pose_delta := 0.0

func build() -> void:
	name = "LighthouseLandmark"
	# Evaluate after the progression director has supplied this frame's eye.
	process_priority = 10
	_rig = _joint(self, "ColossalLighthouseTower")
	var stone := _material(Color("535755"), 0.0)
	stone.set_shader_parameter("paint_bands", true)
	var iron := _material(Color("0c1518"), 0.0)
	var lamp := _material(Color("d8cda6"), 0.65)
	_segment(_rig, "LowerMasonry", 0, foundation_height, foundation_radius, _body_radius(0), stone, 1, Vector2.ZERO, false, 1, 1, 0.0, _foundation_profile())
	for i in SPINE_SECTIONS:
		var joint := _joint(_rig, "SpineJoint%d" % i)
		var r0 := _body_radius(i)
		var r1 := _body_radius(i+1)
		var paint_offset := foundation_height + i*spine_length
		# Open ends sit inside same-stone rounded joints. No facing cap pair,
		# black elbow disc or independent shader deformation at the bend.
		# Recess the cover 2% so its equator cannot z-fight the straight shell.
		_segment(joint, "SpineSection%d" % i, 0, spine_length, r0, r1, stone, 1, Vector2.ZERO, false, 1, 1, paint_offset)
		_socket(joint, "SpineSocket%d" % i, r0*0.98, stone, paint_offset)
		_spine.append(joint)
	_match_foundation_join_normals()
	_neck = _joint(_rig, "Neck")
	_socket(_neck, "NeckSocket", _body_radius(SPINE_SECTIONS) * 0.98, stone, foundation_height+SPINE_SECTIONS*spine_length)
	_segment(_neck, "NeckStem", 0, neck_length, neck_radius, neck_radius*0.95, stone, 1, Vector2.ZERO, false, 1, 1, foundation_height+SPINE_SECTIONS*spine_length)
	_head = _joint(_neck, "LanternHead")
	# Crown geometry is baked once in its own local coordinates, including the
	# established axial stretch. No animated/nonuniform scale enters the head.
	var room_radius := 730.0*lantern_radius_scale
	var room_top := deck_height+0.08*lantern_axial_scale
	_segment(_head,"GalleryCorbel",-corbel_height,0,neck_radius*0.95,gallery_radius*0.97,stone,1,Vector2.ZERO,true,1,1)
	_segment(_head,"GalleryDeck",0,deck_height,gallery_radius,gallery_radius,iron,1,Vector2.ZERO,true,1,1)
	_segment(_head,"LanternRoom",deck_height,room_top,room_radius,room_radius,lamp,1,Vector2.ZERO,true,1,1)
	_segment(_head,"LanternRoof",room_top,room_top+roof_height,room_radius*roof_radius_ratio,room_radius*0.09,iron,1,Vector2.ZERO,true,1,1)
	_segment(_head,"RoofSpire",room_top+roof_height,room_top+roof_height+spire_height,room_radius*0.06,room_radius*0.004,iron,1,Vector2.ZERO,true,1,1)
	_segment(_head,"GalleryHandrail",deck_height+2800,deck_height+3040,gallery_radius*0.985,gallery_radius*0.985,iron,1,Vector2.ZERO,false,1,1)
	for i in 32:
		var angle := TAU * float(i) / 32.0
		_segment(_head,"GalleryBaluster_%d"%i,deck_height,deck_height+2800,125,125,iron,1,Vector2(cos(angle),sin(angle))*gallery_radius*0.985,true,1,1)
	for i in 12:
		var angle := TAU * float(i) / 12.0
		_segment(_head,"LanternMullion_%d"%i,deck_height,room_top,room_radius*0.025,room_radius*0.025,iron,1,Vector2(cos(angle),sin(angle))*room_radius*1.014,true,1,1)
	_batch_head()
	_watch_origin = Marker3D.new()
	_watch_origin.name = "WatchOrigin"
	_watch_origin.position.y = deck_height+0.04*lantern_axial_scale
	_head.add_child(_watch_origin)
	_build_beacon()
	_lantern_interior=preload("res://src/world/lighthouse_lantern.gd").new()
	_lantern_interior.build(_head,_head.get_node("LanternRoom"),room_radius,deck_height,0.08*lantern_axial_scale)
	hydra=preload("res://src/world/lighthouse_hydra.gd").new()
	hydra.build(self)
	_build_reef()
	_aftermath = preload("res://src/world/horizon_lighthouses.gd").new()
	add_child(_aftermath)
	_sync_pose()

func _body_radius(index: int) -> float:
	if index<3:return lower_body_radii[index]*body_radius_scale
	return lerpf(upper_body_radii.x,upper_body_radii.y,float(index-3)/(SPINE_SECTIONS-3))*body_radius_scale

# Meet the first rigid drum with its radial slope. With the single-taper
# defaults this is straight; the existing Hermite join supports authored radii.
# A short straight finish also matches the tessellated edge at the actual joint.
func _foundation_radius_at(height: float) -> float:
	var joint_radius := _body_radius(0)
	var lower_slope := (joint_radius-foundation_radius)/foundation_height
	var upper_slope := (_body_radius(1)-joint_radius)/spine_length
	var width := minf(12000.0,foundation_height*0.5)
	var finish_length := minf(500.0,width*0.05)
	var start := foundation_height-width
	var finish := foundation_height-finish_length
	if height<=start: return foundation_radius+lower_slope*height
	if height>=finish: return joint_radius+upper_slope*(height-foundation_height)
	var length := finish-start
	var t := (height-start)/length
	var r0 := foundation_radius+lower_slope*start
	var r1 := joint_radius-upper_slope*finish_length
	# Cubic Hermite: endpoint radii and derivatives are explicit, in nominal units.
	return (2*t*t*t-3*t*t+1)*r0+(t*t*t-2*t*t+t)*length*lower_slope+(-2*t*t*t+3*t*t)*r1+(t*t*t-t*t)*length*upper_slope

func _foundation_profile() -> PackedVector2Array:
	var width := minf(12000.0,foundation_height*0.5)
	var finish_length := minf(500.0,width*0.05)
	var profile := PackedVector2Array([Vector2(0,foundation_radius)])
	for i in 33:
		var height := lerpf(foundation_height-width,foundation_height-finish_length,float(i)/32.0)
		profile.append(Vector2(height,_foundation_radius_at(height)))
	profile.append(Vector2(foundation_height,_body_radius(0)))
	return profile

# Separate open meshes average their end-ring triangle normals differently.
# Reuse the unchanged first drum's mating normals only on the foundation rim.
# This keeps the shader and every other surface untouched while removing the seam.
func _match_foundation_join_normals() -> void:
	var lower := _rig.get_node("LowerMasonry") as MeshInstance3D
	var first := _spine[0].get_node("SpineSection0") as MeshInstance3D
	var arrays := lower.mesh.surface_get_arrays(0)
	var first_arrays := first.mesh.surface_get_arrays(0)
	var first_vertices: PackedVector3Array=first_arrays[Mesh.ARRAY_VERTEX]
	var first_normals: PackedVector3Array=first_arrays[Mesh.ARRAY_NORMAL]
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	# _segment emits 32 open sectors per ring, triangles (a,c,b), (b,c,d).
	# Match the shared angular sample, not independently rounded radial positions.
	# Keep the closing TAU sample distinct from zero, as in the original mesh.
	const RING_VERTICES := 32*6
	assert(first_vertices.size()==RING_VERTICES and vertices.size()%RING_VERTICES==0,
		"Foundation join requires matching open 32-sector rings")
	var top_start := vertices.size()-RING_VERTICES
	for side in 32:
		var start := side*6
		var next := (side+1)*6 if side<31 else start+3
		assert(first_vertices[start].y==0.0 and first_vertices[next].y==0.0,
			"First spine mating ring is not at zero")
		for pair in [Vector2i(1,start),Vector2i(4,start),Vector2i(5,next)]:
			var index: int = top_start+start+pair.x
			assert(vertices[index].y==foundation_height,"Foundation mating ring is not at its top")
			normals[index]=first_normals[pair.y]
	arrays[Mesh.ARRAY_NORMAL]=normals
	var joined := ArrayMesh.new()
	joined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	lower.mesh=joined

func _joint(parent: Node3D, label: String) -> Node3D:
	var joint := Node3D.new()
	joint.name = label
	parent.add_child(joint)
	return joint

func _socket(parent: Node3D, label: String, radius: float, material: Material, paint_offset := 0.0) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0 * joint_axial_ratio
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

func _segment(parent: Node3D, label: String, start: float, finish: float, r0: float, r1: float, material: Material, rings: int, radial_offset := Vector2.ZERO, capped := true, radius_scale := RADIUS_SCALE, axial_scale := TOWER_HEIGHT, paint_offset := 0.0, profile := PackedVector2Array()) -> void:
	r0 *= radius_scale
	r1 *= radius_scale
	radial_offset *= radius_scale
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := 32 if radial_offset == Vector2.ZERO else 6
	if not profile.is_empty(): rings=profile.size()-1
	for ring in rings:
		var t0 := float(ring) / rings
		var t1 := float(ring + 1) / rings
		var bottom_height := lerpf(start,finish,t0)*axial_scale if profile.is_empty() else profile[ring].x*axial_scale
		var bottom_radius := lerpf(r0,r1,t0) if profile.is_empty() else profile[ring].y*radius_scale
		var top_height := lerpf(start,finish,t1)*axial_scale if profile.is_empty() else profile[ring+1].x*axial_scale
		var top_radius := lerpf(r0,r1,t1) if profile.is_empty() else profile[ring+1].y*radius_scale
		for side in sides:
			var a0 := TAU * float(side) / sides
			var a1 := TAU * float(side + 1) / sides
			var a := Vector3(cos(a0) * bottom_radius + radial_offset.x, bottom_height, sin(a0) * bottom_radius + radial_offset.y)
			var b := Vector3(cos(a1) * bottom_radius + radial_offset.x, a.y, sin(a1) * bottom_radius + radial_offset.y)
			var c := Vector3(cos(a0) * top_radius + radial_offset.x, top_height, sin(a0) * top_radius + radial_offset.y)
			var d := Vector3(cos(a1) * top_radius + radial_offset.x, c.y, sin(a1) * top_radius + radial_offset.y)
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

static func _swing(from:Vector3,to:Vector3)->Basis:
	# atan2 remains continuous for the tiny residual rotations of a large rig.
	var axis:=from.cross(to)
	if axis.length_squared()<1e-16:
		if from.dot(to)>0:return Basis.IDENTITY
		axis=from.cross(Vector3.RIGHT if absf(from.x)<0.9 else Vector3.UP)
	return Basis(axis.normalized(),atan2(from.cross(to).length(),from.dot(to)))

# The live camera in the fixed authoring frame. No boat target, stale point,
# amplified island offsets, or separate body-observer anchor.
func canonical_attention_target() -> Vector3:
	return (_watcher_position-ISLAND_POSITION-_approach_offset)/AUTHORING_MAGNIFICATION

func _sync_pose() -> void:
	_approach_offset=Vector3.ZERO
	var target := canonical_attention_target()
	var pressure := _ease(clampf(finale_pressure,0,1))
	# A fresh session is unaware until the existing acquisition envelope rises.
	# Completion retains awareness; the visible aftermath supplies its own slouch.
	var awareness := 1.0 if persistent_red else maxf(acquisition,pressure)
	var rest_bearing := Vector3(-ISLAND_POSITION.x,0,-ISLAND_POSITION.z).normalized().rotated(Vector3.UP,BOW_AZIMUTH)
	var rest_basis := Basis.looking_at(rest_bearing,Vector3.UP)
	var live_bearing := Vector3(target.x,0,target.z).normalized().rotated(Vector3.UP,BOW_AZIMUTH)
	var bend_bearing := rest_bearing.slerp(live_bearing,awareness).normalized()
	var axis := Vector3.UP.cross(bend_bearing)
	# The spine makes the observing gesture; the crown only completes it.
	# Live depth deepens the bow without introducing a fixed finale bearing.
	var depth := smoothstep(0.0,110.0,-_watcher_position.y)
	var tip_angle := (deg_to_rad(lerpf(30.0,50.0,acquisition)+15.0*depth)+pressure*deg_to_rad(18.0))*awareness
	if aftermath_motion.active:
		tip_angle=deg_to_rad(clampf(aftermath_slouch_degrees,55.0,85.0))
	_spine_poses.clear()
	_spine_angles.clear()
	var neck := Vector3.UP*foundation_height
	var impulse_angle := 0.0
	var last_frame := Basis.looking_at(bend_bearing,Vector3.UP)
	for i in SPINE_SECTIONS:
		var distribution := float(i)/(SPINE_SECTIONS-1)
		if aftermath_motion.active:
			impulse_angle+=deg_to_rad(clampf(aftermath_impulse_degrees,0,6))*aftermath_motion.joints[i]
		var angle := tip_angle*distribution+impulse_angle
		var frame := Basis(axis,angle)*Basis.looking_at(bend_bearing,Vector3.UP)
		if aftermath_motion.active and i>0:
			var local_pitch := tip_angle/float(SPINE_SECTIONS-1)+deg_to_rad(clampf(aftermath_impulse_degrees,0,6))*aftermath_motion.joints[i]
			var local_roll := deg_to_rad(clampf(aftermath_impulse_degrees,0,6))*aftermath_motion.lateral_joints[i]
			var aim: Vector2=aftermath_motion.minds.heads[0].body_aim/7.0
			var joint := Basis(Vector3.UP,aim.x)*Basis(Vector3.RIGHT,-local_pitch+aim.y)*Basis(Vector3.FORWARD,local_roll)
			var rotation := joint.get_rotation_quaternion()
			if rotation.get_angle()>MAX_SPINE_JOINT:
				joint=Basis(Quaternion.IDENTITY.slerp(rotation,MAX_SPINE_JOINT/rotation.get_angle()))
			frame=(last_frame*joint).orthonormalized()
		last_frame=frame
		_spine_poses.append(Transform3D(frame,neck))
		_spine_angles.append(angle)
		neck += frame.y*spine_length
	var base_frame := _spine_poses[-1].basis
	# The crown seat is a continuation of the masonry, never an articulated neck.
	var neck_basis := base_frame
	_neck_pose=Transform3D(neck_basis,neck)
	var pivot := neck+neck_basis.y*neck_length
	var head_basis := neck_basis
	# Minimal independent swing preserves inherited roll. Two further optical-center
	# refinements orient rigid geometry; they never solve a chain endpoint.
	for iteration in 3:
		var optical := pivot+head_basis.y*(deck_height+0.04*lantern_axial_scale)
		var ray := (target-optical).normalized()
		head_basis=_swing((-head_basis.z).normalized(),ray)*head_basis
	# Slow physical approach of the connected structure, not a detached head.
	# The fixed authoring transform keeps pose independent of display compression.
	var optical_local := Vector3(0,deck_height+0.04*lantern_axial_scale,0)
	var rest_optical := ISLAND_POSITION+AUTHORING_MAGNIFICATION*(pivot+rest_basis.slerp(head_basis.orthonormalized(),awareness)*optical_local)
	var rest_render := _watcher_position+(rest_optical-_watcher_position)*LANDMARK_RENDER_SCALE
	var close_watch := _watcher_position+Vector3(0,1800,0)
	# The human explicitly authorized partial crown entry below the rim.
	# A room radius below its optical center places the lower face at the mouth.
	var entry_height := 730.0*lantern_radius_scale*AUTHORING_MAGNIFICATION*LANDMARK_RENDER_SCALE-18.0
	var mouth := Vector3(0,entry_height,196)
	var destination := rest_render.lerp(close_watch,acquisition).lerp(mouth,pressure)
	if aftermath_motion.active: destination=rest_render
	var gaze := (_watcher_position-destination).normalized()
	head_basis=_swing((-head_basis.z).normalized(),gaze)*head_basis
	head_basis=rest_basis.slerp(head_basis.orthonormalized(),awareness)
	if aftermath_motion.active:
		var remembered: Vector3=(aftermath_motion.minds.attention[0]-ISLAND_POSITION)/AUTHORING_MAGNIFICATION
		head_basis=AftermathAttention.solve(aftermath_motion,0,neck_basis,pivot,remembered)
	# Keep the full-width seat behind the gallery's underside as the crown nods.
	# Support of both tapered-seat end circles along crown-up gives the minimum
	# lift out of the embedded corbel housing; no neck bending or mesh reshaping.
	# Re-solving the connected rig's offset below preserves the optical trajectory.
	var crown_up := head_basis.y.normalized()
	var seat_radial_projection := crown_up.cross(neck_basis.y).length()
	var seat_support := maxf(neck_radius*0.95*seat_radial_projection,
		neck_radius*seat_radial_projection-neck_length*crown_up.dot(neck_basis.y))
	# Millimetre-scale render clearance protects the analytic seat plane from
	# float32 rounding at nominal coordinates around 200,000 units.
	pivot += crown_up*(maxf(0.0,seat_support)+(0.1 if aftermath_motion.active else 0.0))
	var optical := pivot+head_basis*optical_local
	_approach_offset=_watcher_position+(destination-_watcher_position)/LANDMARK_RENDER_SCALE-ISLAND_POSITION-AUTHORING_MAGNIFICATION*optical
	if awareness==0.0 or aftermath_motion.active: _approach_offset=Vector3.ZERO
	_head_pose=Transform3D(head_basis.orthonormalized(),pivot)
	if _rig==null:return
	var camera:=get_viewport().get_camera_3d() if is_inside_tree() else null
	var render_eye:Vector3=camera.global_position if camera!=null else _watcher_position
	# Exactly one affine chain: local rig -> fictional world -> compressed
	# render world. Magnification never feeds back into the authored pose.
	rig_to_world=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*apparent_scale),landmark_position+_approach_offset)
	var world_to_render:=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*render_scale),render_eye*(1.0-render_scale))
	rig_to_render=world_to_render*rig_to_world
	_rig.transform=rig_to_render
	if _reef_root!=null:_reef_root.transform=world_to_render*Transform3D(Basis.IDENTITY,landmark_position)
	for i in _spine.size():_spine[i].transform=_spine_poses[i]
	# The first drum stays vertical but carries the rig's yaw. Match its 32-sided
	# cross-section; equal radii alone leave a stepped seam between rotated polygons.
	_rig.get_node("LowerMasonry").basis=_spine_poses[0].basis
	_neck.transform=_neck_pose
	# N^-1 H: subtract nearby origins before rotating. Expanding the affine
	# inverse first subtracts two large rotated positions and loses float32 bits.
	var inverse_neck := _neck_pose.basis.inverse()
	_head.transform=Transform3D(inverse_neck*_head_pose.basis,
		inverse_neck*(_head_pose.origin-_neck_pose.origin))
	# Exact fine tracking is solved in render/player space at WatchOrigin.
	var target_ray:=(_watcher_position-_watch_origin.global_position).normalized()
	# Beam and crown share the awakening. A dormant beam follows the fixed crown
	# forward axis; exact render-space correction is acquired with the same envelope.
	var optical_direction:=(-_head_pose.basis.z).slerp(target_ray,awareness).normalized()
	if aftermath_motion.active:
		optical_direction=-head_basis.z
	var optical_basis:=Basis.looking_at(optical_direction,Vector3.FORWARD if absf(optical_direction.y)>0.98 else Vector3.UP)
	_beacon_pivot.basis=_watch_origin.global_basis.orthonormalized().inverse()*optical_basis
	var red:=maxf(acquisition,1.0 if persistent_red else 0.0)
	var color:=Color("eee1b6").lerp(Color("ef3420"),red).lerp(Color("e00803"),pressure)
	if aftermath_motion.active: color=AftermathAttention.color(aftermath_motion,0)
	for material in _monolith_materials:
		material.set_shader_parameter("aftermath_active",aftermath_motion.active)
		material.set_shader_parameter("signal_tick",float(aftermath_motion.signal_tick))
		material.set_shader_parameter("static_amount",aftermath_motion.static_amount)
		material.set_shader_parameter("light_level",aftermath_motion.light_level)
		material.set_shader_parameter("render_eye",render_eye)
		material.set_shader_parameter("render_scale",render_scale)
		material.set_shader_parameter("attention_color",Vector3(color.r,color.g,color.b))
		material.set_shader_parameter("red_attention",red)
		material.set_shader_parameter("finale_pressure",pressure)
	var beam:=_beacon_pivot.get_node("LighthouseBeam") as MeshInstance3D
	var mat:=beam.material_override as ShaderMaterial
	mat.set_shader_parameter("beam_color",Vector3(color.r,color.g,color.b))
	mat.set_shader_parameter("volume_density",12.0+pressure*8.0)
	mat.set_shader_parameter("beam_energy",(0.7*aftermath_motion.light_level) if aftermath_motion.active else 1.1+pressure*0.6)
	mat.set_shader_parameter("static_amount",aftermath_motion.static_amount if aftermath_motion.active else 0.0)
	var room := _head.get_node("LanternRoom") as MeshInstance3D
	# User prefers the cylindrical static in the version they played.
	room.material_override=room.get_meta("original_lamp_material")
	if aftermath_motion.active: AftermathAttention.apply_lantern(room.material_override,aftermath_motion,0)
	_lantern_interior.visible=false
	hydra.update_pose(_pose_delta)

func head_render_origins() -> Array[Vector3]:
	return [_watch_origin.global_position,hydra.optical.global_position]

func attention_metrics() -> Dictionary:
	var optical := _head_pose*Vector3(0,deck_height+0.04*lantern_axial_scale,0)
	var gross := -_head_pose.basis.z
	var actual := (_watcher_position-_watch_origin.global_position).normalized()
	var beam := -_beacon_pivot.global_basis.orthonormalized().z
	var target := canonical_attention_target()
	var rest_bearing := _watcher_position-ISLAND_POSITION
	return {"live_player":str(_watcher_position),"canonical_target":str(target),
		"body_bearing":str(Vector3(_spine_poses[-1].basis.y.x,0,_spine_poses[-1].basis.y.z).normalized()),
		"bend_plane_bearing":str(Vector3(rest_bearing.x,0,rest_bearing.z).normalized().rotated(Vector3.UP,BOW_AZIMUTH)),
		"signed_tip_degrees":rad_to_deg(_spine_angles[-1]),"gross_forward":str(gross),
		"gross_residual_degrees":rad_to_deg(gross.angle_to((target-optical).normalized())),
		"actual_player_ray":str(actual),"gimbal_correction_degrees":rad_to_deg(gross.angle_to(beam)),
		"exact_player_residual_degrees":rad_to_deg(gross.angle_to(actual)),"beam_dot":beam.dot(actual)}

func _curve_point(t: float) -> Vector3:
	# Retain the existing nominal-coordinate sampling interface for camera/audio
	# callers. It now samples rigid links; the shader does no independent pose.
	if t >= CROWN_ROOT:
		return rig_to_world * (_head_pose * Vector3(0, (t-CROWN_ROOT)/(CROWN_T-CROWN_ROOT)*_watch_origin.position.y, 0))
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
	# atan2 retains small-angle precision as the upright head starts moving.
	return rad_to_deg(atan2(_head_pose.basis.y.cross(Vector3.UP).length(),_head_pose.basis.y.dot(Vector3.UP)))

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
	_pose_delta=delta
	var camera := get_viewport().get_camera_3d()
	if camera!=null: aftermath_motion.minds.observe(delta,_watcher_position,-camera.global_basis.z)
	aftermath_motion.advance(delta)
	if _aftermath != null: _aftermath.revealed = persistent_red
	if _beacon_pivot == null: return
	_sync_pose()
	var pressure:=_ease(clampf(finale_pressure,0,1))
	var red:=maxf(acquisition,1.0 if persistent_red else 0.0)
	var color:=Color("eee1b6").lerp(Color("ef3420"),red).lerp(Color("e00803"),pressure)
	var observing:=(_watcher_position-_watch_origin.global_position).normalized()
	_contact_light.position=_watcher_position-observing*65.0
	_contact_light.look_at(_watcher_position,Vector3.FORWARD if absf(observing.y)>0.98 else Vector3.UP)
	if aftermath_motion.active:
		color=AftermathAttention.color(aftermath_motion,0)
		_contact_light.position=_watch_origin.global_position
		_contact_light.basis=_beacon_pivot.global_basis.orthonormalized()
	_contact_light.light_color=color
	_contact_light.light_energy=aftermath_motion.light_level*0.8 if aftermath_motion.active else acquisition*(1.25+pressure*3.5)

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
