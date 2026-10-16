extends RefCounted
## Compatibility has no ubershader fallback. Render first-use material variants
## behind an opaque loading cover before normal input begins. No physics ticks,
## ritual progression, weather clock advancement or camera changes survive this.
static func run(game: Node3D) -> void:
	if DisplayServer.get_name()=="headless": return
	var tree := game.get_tree()
	var player=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var saved_player: Transform3D=player.transform
	var saved_eye := eye.transform
	var saved_mode := game.process_mode
	var master := AudioServer.get_bus_index("Master")
	var muted := AudioServer.is_bus_mute(master)
	AudioServer.set_bus_mute(master,true)
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var layer := CanvasLayer.new();layer.layer=120
	var cover := ColorRect.new();cover.color=Color("090e13")
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(cover);tree.root.add_child(layer)
	var label := Label.new();label.text="MYSTERIUM SHORE"
	label.position=Vector2(24,24);label.modulate=Color(0.55,0.63,0.68)
	cover.add_child(label)
	var world=game.get_node("ShoreWorld")
	var trail=world.get_node("Terrain/HillMaintenanceSteps")
	var gallery=world.get_node("Abyss/DescentRoute")
	var poses: Array[Vector3]=[saved_player.origin,Vector3(world.road_center(-14),0.85,-14),Vector3(-20,-2,28),Vector3(-30,-4.5,28),Vector3(-74,-1.5,54),Vector3(60,-112.95,245),Vector3(51,-114,241),trail.route[2]+Vector3.UP,trail.route[-2]+Vector3.UP,Vector3(world.road_center(139),0.85,139),gallery.route_points[gallery.route_points.size()/2]+Vector3.UP]
	var start := Time.get_ticks_msec()
	for at in poses:
		player.position=at
		for yaw in [0.0,PI*0.5,PI,PI*1.5]:
			player.rotation=Vector3(0,yaw,0)
			eye.rotation=Vector3(-0.15,0,0)
			for i in 2: await RenderingServer.frame_post_draw
	player.transform=saved_player;eye.transform=saved_eye
	player.update_camera_water_state()
	player.reset_physics_interpolation()
	game.process_mode=saved_mode
	AudioServer.set_bus_mute(master,muted)
	layer.queue_free()
	print("R4B_WARMUP_COMPLETE ms=",Time.get_ticks_msec()-start," views=",poses.size()*4)
