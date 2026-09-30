extends Node3D

## A seated passenger, carried only by the launch's existing flotation transform.
var _clock := 0.0
var _body: Node3D
var _sound: AudioStreamPlayer3D
var _occlusion_clock := 0.0
var _head: Node3D
var _hands: Array[Node3D] = []

func build() -> void:
	name="HoodedPassenger"
	position=Vector3(-0.12,0.32,0.35)
	_body=Node3D.new()
	add_child(_body)
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color=Color("242a29")
	cloth.roughness=0.92
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 12:
		for side in 20:
			var a := _cloth_point(row/12.0,side*TAU/20.0)
			var b := _cloth_point(row/12.0,(side+1)*TAU/20.0)
			var c := _cloth_point((row+1)/12.0,side*TAU/20.0)
			var d := _cloth_point((row+1)/12.0,(side+1)*TAU/20.0)
			ShoreGeometry.add_triangle(st,a,c,b)
			ShoreGeometry.add_triangle(st,b,c,d)
	st.generate_normals()
	ShoreGeometry.add_static_mesh(_body,"SoddenCloak",st.commit(),cloth,false)
	var hood := SphereMesh.new()
	hood.radius=0.30; hood.height=0.64; hood.radial_segments=16; hood.rings=10
	var head := ShoreGeometry.add_static_mesh(_body,"BowedHood",hood,cloth,false)
	head.position=Vector3(0,1.30,-0.18)
	head.rotation.x=-0.57
	_head=head
	var shadow := StandardMaterial3D.new()
	shadow.albedo_color=Color("020404")
	shadow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	var hole := SphereMesh.new()
	hole.radius=0.20; hole.height=0.42; hole.radial_segments=12; hole.rings=8
	var face := ShoreGeometry.add_static_mesh(head,"HoodRecess",hole,shadow,false)
	face.position=Vector3(0,-0.035,-0.285)
	face.scale=Vector3(0.90,1.0,0.40)
	for side in [-1.0,1.0]:
		var arm := CylinderMesh.new()
		arm.top_radius=0.10; arm.bottom_radius=0.065; arm.height=0.8; arm.radial_segments=8
		var sleeve := ShoreGeometry.add_static_mesh(_body,"HangingSleeve",arm,cloth,false)
		sleeve.position=Vector3(side*0.37,0.68,-0.18)
		sleeve.rotation.z=side*0.18
		var hand := SphereMesh.new()
		hand.radius=0.058; hand.height=0.27; hand.radial_segments=8; hand.rings=5
		var skin := StandardMaterial3D.new()
		skin.albedo_color=Color("6e7264"); skin.roughness=0.96
		var fingers := ShoreGeometry.add_static_mesh(_body,"LongKnuckles",hand,skin,false)
		fingers.position=Vector3(side*0.43,0.20,-0.18)
		_hands.append(fingers)
	_sound=AudioStreamPlayer3D.new()
	_sound.name="PassengerBreathing"
	var stream := ShoreResourceCatalog.get_resource("res://assets/audio/maritime/polish/passenger.wav").duplicate() as AudioStreamWAV
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_end=stream.data.size()/2
	_sound.stream=stream
	_sound.unit_size=5.0
	_sound.max_distance=26.0
	_sound.volume_db=-6.0
	_sound.bus="Hollow"
	_sound.position=Vector3(0,1.1,-0.1)
	add_child(_sound)
	_sound.play()

func _cloth_point(t: float,a: float) -> Vector3:
	var radius := lerpf(0.49,0.19,t)+exp(-pow((t-0.68)/0.22,2.0))*0.15
	radius*=1.0+sin(a*7.0+t*1.5)*0.065
	return Vector3(cos(a)*radius,t*1.3,sin(a)*radius*0.58-t*t*0.20)

func _process(delta: float) -> void:
	_clock+=delta
	if _body==null: return
	var burst := smoothstep(-0.25,0.8,sin(_clock*0.79+sin(_clock*0.21)))
	_body.rotation.z=(sin(_clock*79.0)+sin(_clock*47.3)*0.35)*0.065*burst
	_body.rotation.x=-0.10+sin(_clock*67.0)*0.036*burst
	_body.position.y=sin(_clock*83.0)*0.026*burst
	_head.rotation.z=(sin(_clock*61.7)+sin(_clock*91.1)*0.35)*0.08*burst
	_head.rotation.x=-0.57+sin(_clock*37.0)*0.08*burst
	for i in _hands.size():
		_hands[i].rotation.z=sin(_clock*(51.0+i*7.3)+i)*0.14*burst
		_hands[i].position.y=0.2+sin(_clock*(73.0+i*4.7))*0.035*burst
	_occlusion_clock+=delta
	if _occlusion_clock>0.25:
		_occlusion_clock=0.0
		var player := get_parent().get_parent().get_parent().get_parent().get_node_or_null("Player") as ShorePlayer
		if player!=null and player.global_position.distance_to(global_position)<35.0:
			var eye := player.get_node("FirstPersonCamera") as Camera3D
			var ray := PhysicsRayQueryParameters3D.create(eye.global_position,_sound.global_position)
			ray.exclude=[player.get_rid(),get_parent().get_node("BoatHullCollision").get_rid()]
			var obstructed := not get_world_3d().direct_space_state.intersect_ray(ray).is_empty()
			_sound.volume_db=-15.0 if obstructed else -6.0
			_sound.attenuation_filter_cutoff_hz=1500.0 if obstructed else 10000.0
