extends "res://tests/integration/flood_intensity_preview.gd"
## Five identical review cameras and real simulation, no camera steering.
func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	player.set_physics_process(false); ritual.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	for i in 30: await process_frame
	Engine.time_scale=0; game.process_mode=Node.PROCESS_MODE_DISABLED
	var baseline: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://docs/reviews/r2-flood-intensity/candidate-manifest.json"))
	var views := ["01-rest-chamber.png","02-route-rise-06.png","02-route-rise-12.png","07-near-surge.png","05-shallow.png"]
	for label in views:
		var frame: Dictionary=baseline.frames.filter(func(f): return f.file==label)[0]
		set_state(frame.state.ritual_age,frame.state.camera,frame.state.ocean_clock)
		await capture(label.trim_suffix(".png"))
	var mid: Dictionary=baseline.frames.filter(func(f): return f.file=="02-route-rise-12.png")[0]
	set_state(17.0*37.0/42.0,mid.state.camera,28.0)
	game.process_mode=Node.PROCESS_MODE_INHERIT; Engine.time_scale=1
	ritual.set_physics_process(true)
	for tick in 361:
		await physics_frame
		if tick%4==0: await capture_live("wave-%03d"%(tick/4))
	game._debug_respawn()
	player.position=basin.approach[-1]+Vector3(0,1.49,-1.5); player.velocity=Vector3.ZERO
	for i in 30: await physics_frame
	var binding: Node3D=ocean.signals.red.interaction
	var offset := binding.global_position-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	Input.action_press("interact")
	for i in 2: await physics_frame
	Input.action_release("interact")
	check(ritual.age>=0 and basin.response_count==1,"actual interaction")
	var start := player.position
	var max_lift := 0.0
	var collision_samples := []
	for tick in 1261:
		await physics_frame
		max_lift=maxf(max_lift,player.position.y-start.y)
		if tick%4==0:
			if tick>=360 and tick<=960: await capture_live("lift-%03d"%((tick-360)/4))
			collision_samples.append(collision_snapshot())
	check(max_lift>12.0,"actual flood lift")
	game._debug_respawn(); game._debug_respawn()
	for i in 4: await physics_frame
	check_reset()
	# Reproduce the earlier overhead observation, recording actual collider names.
	player.position=Vector3(30,-116.8,220); player.velocity=Vector3.ZERO
	player.rotation.y=0; player._camera_pitch=0.12
	ritual._begin()
	var obstruction := []
	for tick in 601:
		await physics_frame
		if tick%6==0: obstruction.append(collision_snapshot())
	var before_escape := player.position
	Input.action_press("move_right"); Input.action_press("swim")
	for tick in 180: await physics_frame
	Input.action_release("move_right"); Input.action_release("swim")
	var escape_distance := player.position.distance_to(before_escape)
	check(escape_distance>1.0,"ordinary input could not move from obstruction")
	game._debug_respawn()
	for i in 4: await physics_frame
	check_reset()
	var manifest := {"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"viewport":[480,270],"seed":711,"frames":records,"max_actual_lift":max_lift,"rise_collisions":collision_samples,"overhead_probe":obstruction,"ordinary_input_escape_distance":escape_distance,"passed":not failed,"clock_policy":"Same five prior-candidate camera matrices, ritual states and water clocks; frozen shader TIME after 30 frame warmup. Clips are real production simulation at 60Hz, every fourth physics tick, no scripted camera translation/aim. Actual relocated interaction; separate declared obstruction reproduction."}
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE); file.store_string(JSON.stringify(manifest,"  ")); file.close()
	print("WATER_MOTION_PREVIEW_","FAIL" if failed else "PASS"," lift=",max_lift," escape=",escape_distance)
	await game._quit_cleanly(2 if failed else 0)

func collision_snapshot() -> Dictionary:
	var colliders := []
	for i in player.get_slide_collision_count():
		var hit := player.get_slide_collision(i)
		colliders.append({"name":str(hit.get_collider().get_path()),"normal":str(hit.get_normal())})
	return {"age":ritual.age,"position":str(player.position),"vy":player.velocity.y,"ceiling":player.is_on_ceiling(),"underwater":player.underwater_depth,"colliders":colliders}
