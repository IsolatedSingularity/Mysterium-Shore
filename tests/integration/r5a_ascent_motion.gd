extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var player=game.get_node("Player");player._automated_input=true
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	# Staged start for a short clip only. The separate route test proves travel
	# from spawn without teleportation and includes the complete return.
	player.position=trail.route[4]+Vector3.UP*.9
	for i in 15:await physics_frame
	var out:="res://artifacts/r5a-review/ascent-motion/"
	DirAccess.make_dir_recursive_absolute(out+"walk")
	var started:=Time.get_ticks_msec();var next_frame:=started;var frame:=0;var rows=[]
	Input.action_press("move_forward")
	while Time.get_ticks_msec()-started<10000:
		await process_frame
		var target: Vector3=trail.route[5] if Time.get_ticks_msec()-started<5000 else trail.route[4]
		var direction: Vector3=target-player.position
		player.rotation.y=atan2(-direction.x,-direction.z)
		player._camera_pitch=.15 if Time.get_ticks_msec()-started<5000 else -.2
		if Time.get_ticks_msec()<next_frame:continue
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_msec();var file:="walk/%05d.png"%frame
		root.get_texture().get_image().save_png(out+file)
		rows.append({"file":file,"clip":"walk","elapsed_ms":now-started,"position":str(player.position)})
		frame+=1;next_frame=now+33
	Input.action_release("move_forward")
	FileAccess.open(out+"frames.json",FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
	print("ASCENT_MOTION_CAPTURE_COMPLETE staged start, actual forward/return input, not performance")
	await game._quit_cleanly(0)
