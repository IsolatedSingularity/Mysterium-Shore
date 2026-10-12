extends SceneTree
## Real-clock gallery benchmark OR separate staged normal-camera media/feedback.
var game: Node3D
var player: ShorePlayer
var out := ""
var frames := 0
var samples: Array = []
var failures: Array = []
func _initialize() -> void: call_deferred("run")
func stats(values: Array) -> Dictionary:
	var sorted := values.duplicate(); sorted.sort()
	var total := 0.0
	for value in sorted: total+=value
	return {"frames":sorted.size(),"mean_ms":total/sorted.size(),"p95_ms":sorted[int(ceil(sorted.size()*0.95))-1],"max_ms":sorted[-1],"over_16_67_ms":sorted.filter(func(x): return x>1000.0/60.0).size()}
func look(at: Vector3) -> void:
	var toward: Vector3 = at-player.get_node("FirstPersonCamera").global_position
	player.rotation.y=atan2(-toward.x,-toward.z); player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
func run() -> void:
	out=OS.get_environment("SHORE_R3_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	var media := "--media" in OS.get_cmdline_user_args()
	Engine.max_fps=0
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	player=game.get_node("Player")
	var gallery := game.get_node("ShoreWorld/Abyss/DescentRoute")
	var route: PackedVector3Array=gallery.route_points
	var silence := AudioEffectAmplify.new(); silence.volume_db=-80
	AudioServer.add_bus_effect(0,silence)
	for view in [["entry",1],["landing",280],["basin",640]]:
		var index: int=view[1]
		player.position=route[index]+Vector3.UP*0.8; player.velocity=Vector3.ZERO
		look(route[mini(index+6,641)] if index<640 else gallery.get_node("RedTidalBasin").approach[3])
		for i in 240: await RenderingServer.frame_post_draw
		if media:
			root.get_texture().get_image().save_png(out+"/"+view[0]+".png")
		else:
			var values: Array=[]
			var last := Time.get_ticks_usec()
			for i in 1440:
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec(); values.append(float(now-last)/1000.0); last=now
			var result := stats(values)
			if result.p95_ms>1000.0/60.0: failures.append(view[0]+" misses 60fps p95")
			samples.append({"view":view[0],"stats":result,"raw_ms":values,"camera":str(player.get_node("FirstPersonCamera").global_transform)})
	if media:
		# P from the deep landing, followed by ordinary walking and repeated P.
		var waypoint := 1
		for tick in 600:
			if tick in [30,360,363]:
				waypoint=1
				var key := InputEventKey.new(); key.physical_keycode=KEY_P; key.pressed=true; Input.parse_input_event(key)
				key=InputEventKey.new(); key.physical_keycode=KEY_P; key.pressed=false; Input.parse_input_event(key)
			if tick in [90,420]: Input.action_press("move_forward")
			if tick in [300,590]: Input.action_release("move_forward")
			if Input.is_action_pressed("move_forward"):
				var direction := Vector2(route[waypoint].x-player.position.x,route[waypoint].z-player.position.z)
				if direction.length()<0.24: waypoint=mini(waypoint+1,30)
				player.rotation.y=atan2(-direction.x,-direction.y)
			await physics_frame
			if tick%4==0:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out+"/frame-%04d.png"%frames); frames+=1
		var d4 := route[5]-route[3]
		var target := route[4]-Vector3(-d4.z,0,d4.x).normalized()*1.65
		var d8 := route[9]-route[7]
		player.position=route[8]-Vector3(-d8.z,0,d8.x).normalized()*1.65+Vector3.UP*0.8
		player.velocity=Vector3.ZERO
		Input.action_press("move_forward")
		for i in 240:
			var direction := Vector2(target.x-player.position.x,target.z-player.position.z)
			player.rotation.y=atan2(-direction.x,-direction.y)
			await physics_frame
		Input.action_release("move_forward")
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/left-entry-contact.png")
		samples.append({"diagnostic_target":str(target),"diagnostic_player":str(player.position),"horizontal_error":Vector2(target.x-player.position.x,target.z-player.position.z).length()})
		# The reproduced headland snag supplies an actually stationary input probe.
		Input.action_press("move_forward")
		var at := player.position
		var bob := player._bob_phase
		var footsteps := 0
		var previous := player._step_cooldown
		for i in 120:
			await physics_frame
			if player._step_cooldown>previous: footsteps+=1
			previous=player._step_cooldown
		Input.action_release("move_forward")
		var displacement := player.position.distance_to(at)
		var bob_delta := player._bob_phase-bob
		if displacement>0.02 or absf(bob_delta)>0.001 or footsteps>0: failures.append("blocked movement feedback")
		samples.append({"blocked_displacement":displacement,"blocked_bob_delta":bob_delta,"blocked_step_events":footsteps})
	var f := FileAccess.open(out+"/result.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":failures.is_empty(),"failures":failures,"media":media,"samples":samples,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"cpu":OS.get_processor_name(),"audio":AudioServer.get_driver_name(),"internal":str(root.get_visible_rect().size),"window":str(DisplayServer.window_get_size()),"fov":player.get_node("FirstPersonCamera").fov,"physics_ticks":Engine.physics_ticks_per_second,"physics":game.get_world_3d().direct_space_state.get_class(),"policy":"Staged gallery positions, live physics and natural atmosphere. Performance: 240 rendered warmup then 1440 samples per view; uncapped real clock, no screenshots in measurement. Media: separate fixed60 run, 15fps silent clip, physical P dispatch and normal forward input, no route certification."},"  ")); f.close()
	print("R3_GALLERY_","PASS" if failures.is_empty() else "FAIL")
	await game._quit_cleanly(0 if failures.is_empty() else 2)

