extends Node3D
## Authored rear branch in the primary's nominal frame. Rigid members emerge
## through local reveal planes with moving stone closure faces. No actor scaling.
const ATTACH_SECTION := 4
const REAR_SPLAY := 0.25 # Radians about the stable spine frame, not camera/gaze.
const LENGTHS := [31000.0,31000.0,30000.0,29000.0,27000.0]
const RADII := [18500.0,17300.0,15800.0,14200.0,12800.0,12000.0]
var owner_tower: ShoreLighthouse
var members: Array[Node3D]=[]
var member_materials: Array[ShaderMaterial]=[]
var caps: Array[Node3D]=[]
var poses: Array[Transform3D]=[]
var exposed := PackedFloat32Array([0,0,0,0,0])
var head: Node3D
var optical: Marker3D
var beacon: Node3D
var lantern: Node3D
var head_pose := Transform3D.IDENTITY
var attachment := Transform3D.IDENTITY
var _junction: Node3D
var _doors: Array[Node3D]=[]
var _head_materials: Array[ShaderMaterial]=[]
var _eye_target := Vector3.ZERO
var _has_target := false
var _crown_socket: Node3D

func build(tower: ShoreLighthouse) -> void:
	owner_tower=tower
	name="RearStructuralBranch"
	tower._rig.add_child(self)
	var stone: ShaderMaterial=tower._material(Color("535755"),0.0)
	stone.set_shader_parameter("paint_bands",true)
	_junction=tower._joint(self,"MasonryJunction")
	tower._socket(_junction,"SharedLoadHousing",RADII[0]*1.07,stone)
	for i in 4:
		var hinge: Node3D=tower._joint(_junction,"OpeningCorbel%d"%i)
		hinge.position=Vector3(cos(i*TAU/4)*15000,0,sin(i*TAU/4)*15000)
		var box := MeshInstance3D.new()
		var mesh := BoxMesh.new(); mesh.size=Vector3(7500,17000,7500)
		box.mesh=mesh; box.material_override=stone
		box.position.y=4000
		hinge.add_child(box); _doors.append(hinge)
	for i in 5:
		var joint: Node3D=tower._joint(self,"RearSpine%d"%i)
		var material: ShaderMaterial=stone.duplicate()
		member_materials.append(material)
		tower._segment(joint,"ExtrudingMasonry",0,LENGTHS[i],RADII[i],RADII[i+1],material,1,Vector2.ZERO,false,1,1,150000+i*30000)
		tower._socket(joint,"RigidLoadSocket",RADII[i]*0.98,stone,150000+i*30000)
		var cap: Node3D=tower._joint(joint,"MovingStoneClosure")
		tower._segment(cap,"ClosureFace",-260,0,RADII[i+1],RADII[i+1],stone,1,Vector2.ZERO,true,1,1,150000+(i+1)*30000)
		members.append(joint); caps.append(cap)
	head=tower._joint(self,"SecondaryLanternHead")
	_crown_socket=tower._joint(self,"SecondaryCrownHousing")
	tower._socket(_crown_socket,"FullWidthSeat",RADII[-1]*1.01,stone,300000)
	var iron: ShaderMaterial=tower._material(Color("0c1518"),0.0)
	var lamp: ShaderMaterial=tower._material(Color("d8cda6"),0.65)
	_head_materials=[stone.duplicate(),iron.duplicate(),lamp.duplicate()]
	var radius := 12400.0
	tower._segment(head,"GalleryCorbel",-6500,0,12000,14800,_head_materials[0],1,Vector2.ZERO,true,1,1)
	tower._segment(head,"GalleryDeck",0,2400,15100,15100,_head_materials[1],1,Vector2.ZERO,true,1,1)
	tower._segment(head,"LanternRoom",2400,26400,radius,radius,_head_materials[2],1,Vector2.ZERO,true,1,1)
	tower._segment(head,"LanternRoof",26400,33700,radius*1.09,1700,_head_materials[1],1,Vector2.ZERO,true,1,1)
	tower._segment(head,"RoofSpire",33700,39200,950,80,_head_materials[1],1,Vector2.ZERO,true,1,1)
	tower._segment(head,"GalleryHandrail",5100,5400,14800,14800,_head_materials[1],1,Vector2.ZERO,false,1,1)
	for i in 24:
		var a := i*TAU/24
		tower._segment(head,"Baluster%d"%i,2400,5100,150,150,_head_materials[1],1,Vector2(cos(a),sin(a))*14800,true,1,1)
	for i in 10:
		var a := i*TAU/10
		tower._segment(head,"Mullion%d"%i,2400,26400,390,390,_head_materials[1],1,Vector2(cos(a),sin(a))*radius*1.014,true,1,1)
	optical=Marker3D.new(); optical.name="SecondaryWatchOrigin"
	optical.position.y=14400; head.add_child(optical)
	beacon=tower._joint(optical,"SecondaryBeaconPivot")
	var beam: MeshInstance3D=tower._beacon_pivot.get_node("LighthouseBeam").duplicate()
	beam.material_override=beam.material_override.duplicate()
	beacon.add_child(beam)
	lantern=preload("res://src/world/lighthouse_lantern.gd").new()
	lantern.build(head,head.get_node("LanternRoom"),radius,2400.0,24000.0)
	head.get_node("LanternRoom").material_override=_head_materials[2]
	visible=false

func update_pose(delta: float) -> void:
	var t := owner_tower
	var motion = t.aftermath_motion
	visible=motion.growth_age>=0.0
	if not visible: return
	# +Z of the authored spine is its rear, independent of optical gaze.
	var spine: Transform3D=t._spine_poses[ATTACH_SECTION]
	attachment=spine*Transform3D(Basis.IDENTITY,Vector3(0,7000,12000))
	_junction.transform=attachment*Transform3D(Basis(Vector3.UP,REAR_SPLAY)*Basis(Vector3.RIGHT,deg_to_rad(68)),Vector3.ZERO)
	var opening_amount := smoothstep(0.0,0.14,motion.growth)
	for i in 4: _doors[i].rotation.z=(1 if i%2==0 else -1)*opening_amount*0.48
	var cursor: Vector3=attachment.origin
	var accumulated := 0.0
	poses.clear()
	for i in 5:
		var reveal := smoothstep(float(i)*0.15+0.06,float(i)*0.15+0.38,motion.growth)
		exposed[i]=LENGTHS[i]*reveal
		accumulated+=deg_to_rad(5.5)*motion.secondary_joints[i]
		var angle: float=deg_to_rad([70.0,88.0,108.0,125.0,136.0][i])+accumulated
		var splay: float=[0.25,0.50,0.75,1.0,1.15][i]+deg_to_rad(14.0)*motion.opposition*float(i)/4.0
		var basis := spine.basis*Basis(Vector3.UP,splay)*Basis(Vector3.RIGHT,angle)
		var pose := Transform3D(basis,cursor)
		poses.append(pose); members[i].transform=pose
		members[i].visible=reveal>0.0001
		member_materials[i].set_shader_parameter("reveal_height",exposed[i])
		caps[i].position.y=exposed[i]
		cursor+=basis.y*exposed[i]
	var crown_reveal := smoothstep(0.69,1.0,motion.growth)
	_crown_socket.transform=Transform3D(poses[-1].basis,cursor)
	_crown_socket.visible=exposed[-1]>0.01
	head.visible=crown_reveal>0.001
	var gaze := (t._watcher_position-(t.rig_to_render*cursor)).normalized()
	if not _has_target: _eye_target=gaze; _has_target=true
	_eye_target=_eye_target.slerp(gaze,1.0-exp(-maxf(delta,0.0)/1.65)).normalized()
	var lag := _eye_target.angle_to(gaze)
	if lag>deg_to_rad(3): _eye_target=gaze.slerp(_eye_target,deg_to_rad(3)/lag)
	var head_basis: Basis=poses[-1].basis
	# Turn around the existing curved seat; never swing its up-axis to force aim.
	var planar := (_eye_target-head_basis.y*_eye_target.dot(head_basis.y)).normalized()
	var turn := atan2(head_basis.y.dot((-head_basis.z).cross(planar)),(-head_basis.z).dot(planar))
	head_basis=head_basis*Basis(Vector3.UP,clampf(turn,deg_to_rad(-50),deg_to_rad(50)))
	var nod: float=asin(clampf(_eye_target.dot(head_basis.y),-1.0,1.0))+deg_to_rad(3)*motion.head_response.y
	head_basis=head_basis*Basis(Vector3.RIGHT,clampf(nod,deg_to_rad(-12),deg_to_rad(12)))
	var support := RADII[-1]*head_basis.y.cross(poses[-1].basis.y).length()
	cursor+=head_basis.y*(support+0.2)
	head_pose=Transform3D(head_basis.orthonormalized(),cursor)
	head.transform=head_pose
	for material in _head_materials: material.set_shader_parameter("reveal_height",lerpf(-6500,40000,crown_reveal))
	lantern.visible=false
	_head_materials[2].set_shader_parameter("signal_tick",float(motion.signal_tick)+7.0)
	_head_materials[2].set_shader_parameter("static_amount",clampf(motion.head_strain.y*1.4,0.0,1.0))
	_head_materials[2].set_shader_parameter("light_level",motion.head_light.y)
	# Recompute at the actual optical center after the support correction.
	var optical_ray := (t._watcher_position-optical.global_position).normalized()
	var ray := optical_ray.slerp(_eye_target,0.35).normalized().rotated(spine.basis.x,deg_to_rad(8)*motion.head_departure.y)
	var optical_basis := Basis.looking_at(ray,Vector3.FORWARD if absf(ray.y)>0.98 else Vector3.UP)
	beacon.basis=optical.global_basis.orthonormalized().inverse()*optical_basis
	beacon.visible=crown_reveal>0.50
	var beam_material: ShaderMaterial=beacon.get_node("LighthouseBeam").material_override
	beam_material.set_shader_parameter("beam_color",Vector3(0.68,0.83,1.0).lerp(Vector3(1,0.04,0.01),motion.head_red.y))
	beam_material.set_shader_parameter("beam_energy",motion.head_light.y*0.32*smoothstep(0.50,0.80,crown_reveal))
	beam_material.set_shader_parameter("volume_density",12.0)
	beam_material.set_shader_parameter("static_amount",0.0)
	for material in member_materials+_head_materials:
		material.set_shader_parameter("aftermath_active",true)
		material.set_shader_parameter("render_eye",t._watcher_position)
		material.set_shader_parameter("render_scale",t.render_scale)

func metrics() -> Dictionary:
	var gap := 0.0
	for i in range(1,poses.size()): gap=maxf(gap,poses[i].origin.distance_to(poses[i-1]*Vector3(0,exposed[i-1],0)))
	return {"visible":visible,"exposed":Array(exposed),"attachment_gap":gap,
		"attachment":[attachment.origin.x,attachment.origin.y,attachment.origin.z],
		"head_determinant":head_pose.basis.determinant(),"head_origin":str(optical.global_position)}
