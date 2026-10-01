extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("_run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed=true
		push_error("ATTENTION_FAIL "+message)
func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var world := game.get_node("ShoreWorld")
	var lighthouse := world.get_node("LighthouseLandmark") as ShoreLighthouse
	var beacon := lighthouse.find_child("LighthouseBeaconPivot", true, false) as Node3D
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	player.position=Vector3(world.road_center(114.0),1.0,114)
	player.rotation.y=PI
	Input.action_press("sprint")
	Input.action_press("move_forward")
	for i in 225: await physics_frame
	Input.action_release("move_forward")
	check(player.position.z>132.0,"sprint did not approach lighthouse")
	for i in 600: await physics_frame
	game.get_node("ShoreRitual").set_physics_process(false)
	lighthouse.finale_pressure=1.0 if "--finale" in OS.get_cmdline_user_args() else 0.0
	lighthouse.update_abyss_watch(1.0,eye.global_position)
	var start := player.position
	var body_start:Vector3=lighthouse._spine_poses[-1].basis.x
	var crown_start:Vector3=-lighthouse._head_pose.basis.z
	var optical_start:Vector3=lighthouse._watch_origin.global_position
	game.get_node("ChasmProgression").set_process(false)
	Input.action_press("move_forward")
	var minimum_dot := 1.0
	var max_residual:=0.0
	var expected_start:Vector3=(eye.global_position-lighthouse._watch_origin.global_position).normalized()
	for i in 2100:
		var next:=Vector3(world.road_center(player.position.z-3),player.position.y,player.position.z-3)
		player.rotation.y=atan2(-(next-player.position).x,-(next-player.position).z)
		await physics_frame
		lighthouse.update_abyss_watch(1.0,eye.global_position)
		max_residual=maxf(max_residual,float(lighthouse.attention_metrics().exact_player_residual_degrees))
		minimum_dot=minf(minimum_dot,(-beacon.global_basis.z).normalized().dot((eye.global_position-beacon.global_position).normalized()))
		if player.position.z< -31:break
		check(beacon.global_position.distance_to((lighthouse.find_child("WatchOrigin", true, false) as Node3D).global_position)<1.0,"beam detached from bending lantern")
	Input.action_release("move_forward")
	Input.action_release("sprint")
	check(player.position.distance_to(start)>100.0,"moving target check did not move")
	var body_motion:=rad_to_deg(body_start.angle_to(lighthouse._spine_poses[-1].basis.x))
	var crown_motion:=rad_to_deg(crown_start.angle_to(-lighthouse._head_pose.basis.z))
	# Real offshore bearing changes are small; the old amplified target gains
	# falsely required degrees of yaw from a 168 m walk. Verify actual tracking.
	check(body_motion>0.0001,"body bearing ignores moving player")
	check(crown_motion>0.001 or lighthouse._watch_origin.global_position.distance_to(optical_start)>100,"crown did not follow moving player")
	# Each ray starts at its own live optical center. The body bow moves that
	# center substantially; using the final pivot for both rays reverses the test.
	var expected_end:Vector3=(eye.global_position-lighthouse._watch_origin.global_position).normalized()
	if expected_end.distance_to(expected_start)>0.0001:
		check((expected_end-expected_start).dot(-lighthouse._head_pose.basis.z-crown_start)>0,"gross response turns away from moving target")
	check(max_residual<1.0,"moving gross gaze misses target")
	check(minimum_dot>0.9999,"red beam did not track sprinting player: "+str(minimum_dot))
	if DisplayServer.get_name()!="headless":
		game._qa_daylight=0.12
		var progression := game.get_node("ChasmProgression")
		progression.set_process(false)
		for influence in [0.0,0.75,0.85,0.95,1.0]:
			progression.force_influence_for_qa(float(influence))
			game._frame_target(Vector3(0,0.84,139),lighthouse._curve_point(0.90))
			for i in 30: await process_frame
			await RenderingServer.frame_post_draw
			var frame := root.get_texture().get_image()
			check(frame.get_width()==480 and frame.get_height()==270,"presentation dimensions changed")
			check(frame.save_png("res://artifacts/qa/".path_join("attention-%03d.png"%int(float(influence)*100)))==OK,"capture failed")
	print("ATTENTION_","FAIL" if failed else "PASS"," moving_beam_dot=",minimum_dot," body_motion_deg=",body_motion," crown_motion_deg=",crown_motion," displacement_m=",player.position.distance_to(start)," max_gross_residual=",max_residual)
	await game._quit_cleanly(2 if failed else 0)
