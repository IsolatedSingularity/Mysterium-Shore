extends SceneTree
## Staged shortcut/recovery checks, explicitly NOT route certification.
var game: Node3D
var player: ShorePlayer
var failures: Array = []
var events := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	if not ok: failures.append(why); push_error(why)
func key(code: Key, echo := false) -> void:
	var event := InputEventKey.new(); event.physical_keycode=code; event.pressed=true; event.echo=echo
	Input.parse_input_event(event)
	await physics_frame
	event=InputEventKey.new(); event.physical_keycode=code; event.pressed=false; Input.parse_input_event(event)
func run() -> void:
	var state := "ordinary"
	var code := KEY_P
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--state="): state=arg.trim_prefix("--state=")
		if arg=="--R": code=KEY_R
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	player=game.get_node("Player")
	player.debug_chasm_requested.connect(func(): events+=1)
	player.debug_respawn_requested.connect(func(): events+=1)
	var world := game.get_node("ShoreWorld")
	var gallery := world.get_node("Abyss/DescentRoute")
	var basin := gallery.get_node("RedTidalBasin")
	var ocean := world.get_node("Ocean")
	var ritual := game.get_node("ShoreRitual")
	for i in 30: await physics_frame
	if state!="ordinary":
		var binding: Node3D=ocean.signals.red.interaction
		var outward: Vector3=basin.approach[2]-binding.global_position; outward.y=0; outward=outward.normalized()
		player.position=binding.global_position+outward*1.65-Vector3.UP
		player.velocity=Vector3.ZERO
		for i in 30: await physics_frame
		check(player.is_in_water,"staged underwater state absent")
		if state!="underwater":
			var toward: Vector3=binding.global_position-player.get_node("FirstPersonCamera").global_position
			player.rotation.y=atan2(-toward.x,-toward.z); player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
			Input.action_press("interact"); await physics_frame; await physics_frame; Input.action_release("interact")
			check(ritual.age>=0,"binding did not start ritual")
			var age := float(state) if state.is_valid_float() else 18.5
			for i in 1200:
				if ritual.age>=age or ritual.completed: break
				await physics_frame
			if state=="recovery-early":
				for i in 12: await physics_frame
			elif state=="recovery-late":
				for i in 60: await physics_frame
			elif state=="aftermath":
				for i in 240: await physics_frame
	var discovered: bool=ocean.signals.red.collected
	var completed: bool=ritual.completed
	var recoveries: int=ritual.recovery_count
	var responses: int=basin.response_count
	await key(code,true)
	check(events==0,"echo generated reset")
	for i in 3: await key(code)
	check(events==3,"physical key dispatch/repeated request")
	check(player.velocity.length()<0.5 and player.forced_upflow==0 and player.ritual_shake==0,"motion cleanup")
	check(player.underwater_depth==0 and player.camera_immersion==0 and player.camera_water_depth==0,"immersion cleanup")
	check(game._fade_rect.color.a==0 and not game._is_respawning and player.is_physics_processing(),"fade/recovery ownership")
	check(not ritual._horn.playing and not basin._response.playing,"immediate voice cleanup")
	for i in 180: await physics_frame
	var destination: Vector3=gallery.route_points[0] if code==KEY_P else player._spawn_position
	check(Vector2(player.position.x-destination.x,player.position.z-destination.z).length()<0.05,"wrong destination or competing old recovery")
	check(player.is_on_floor(),"arrival not grounded")
	check(ocean.signals.red.collected==discovered and ritual.completed==completed and ritual.recovery_count==recoveries and basin.response_count==responses,"session semantics changed")
	check(ritual.age<0 and ShoreRedSeaState.rise==0 and not basin._response.playing,"ritual cleanup")
	check(ritual._breakoff.events.is_empty() and ritual._breakoff._voices.all(func(v): return not v.playing),"destruction cleanup")
	var before := player.position
	Input.action_press("move_forward")
	for i in 30: await physics_frame
	Input.action_release("move_forward")
	check(player.position.distance_to(before)>1,"movement inactive after reset")
	var look_checked := false
	if DisplayServer.get_name()!="headless":
		root.grab_focus(); await create_timer(0.3).timeout
		player._automated_input=false; player._capture_mouse()
		var previous := Vector2(player.rotation.y,player._camera_pitch)
		var motion := InputEventMouseMotion.new(); motion.relative=Vector2(13,-7)
		var expected := -root.get_final_transform().affine_inverse().basis_xform(motion.relative)*ShorePlayer.MOUSE_SENSITIVITY
		Input.parse_input_event(motion); await process_frame
		var change := Vector2(angle_difference(previous.x,player.rotation.y),player._camera_pitch-previous.y)
		look_checked=root.has_focus() and change.distance_to(expected)<0.00001
		check(look_checked,"focused free look inactive")
		player._release_mouse(); player._automated_input=true
	var f := FileAccess.open(OS.get_environment("SHORE_R3_RESULT"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":failures.is_empty(),"failures":failures,"state":state,"key":OS.get_keycode_string(code),"events":events,"discovered":discovered,"completed":completed,"recoveries":recoveries,"responses":responses,"arrival":str(before),"free_look_checked":look_checked,"policy":"Staged state, live ritual from E; physical key events through input dispatch; 3 repeats plus ignored echo."},"  ")); f.close()
	print("R3_SHORTCUT_","PASS" if failures.is_empty() else "FAIL"," ",state)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
