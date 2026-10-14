extends SceneTree
## Real-time walking with production physics, camera, mix and source positions.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var out := OS.get_environment("SHORE_INDUSTRIAL_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	var player=game.get_node("Player")
	var abyss=game.get_node("ShoreWorld/Abyss")
	game._qa_daylight=0.12
	var recorder := AudioEffectRecord.new(); recorder.format=AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus_effect(0,recorder)
	var mute := AudioEffectAmplify.new(); mute.volume_db=-80; AudioServer.add_bus_effect(0,mute)
	for i in 30: await physics_frame
	var trace := []; var frame := 0; var capture_at := 0.0; var first := Time.get_ticks_usec()
	recorder.set_recording_active(true)
	for window in [[0.16,10.0],[0.365,10.0],[0.82,10.0]]:
		player.position=abyss.route_point(window[0])+Vector3.UP*0.85; player.velocity=Vector3.ZERO
		var index: int=int(window[0]*640)+2
		for i in 15: await physics_frame
		var start := Time.get_ticks_usec()
		Input.action_press("move_forward")
		while (Time.get_ticks_usec()-start)/1000000.0<window[1]:
			var target: Vector3=abyss._route.route_points[mini(index,641)]
			var delta: Vector3=target-player.position
			if Vector2(delta.x,delta.z).length()<0.8 and index<640: index+=1
			player.rotation.y=atan2(-delta.x,-delta.z)
			player._camera_pitch=deg_to_rad(-10.0)
			await physics_frame
			var elapsed := (Time.get_ticks_usec()-first)/1000000.0
			if elapsed>=capture_at:
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out+"/frame-%04d.png"%frame)
				trace.append({"time":elapsed,"position":str(player.position),"on_floor":player.is_on_floor(),"surface":player._last_surface,"fov":player.get_node("FirstPersonCamera").fov})
				frame+=1; capture_at=elapsed+1.0/12.0
		Input.action_release("move_forward")
	recorder.set_recording_active(false); recorder.get_recording().save_to_wav(out+"/natural.wav")
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"source":OS.get_environment("SHORE_CAPTURE_COMMIT"),"scope":"Three staged route starts, real-time ordinary forward input and production physics. Master after limiter captured before monitor mute. No events forced; camera follows route heading at fixed minus10-degree pitch.","frames":trace,"audio_events":game.get_node("IndustrialAcoustics").events},"  "))
	print("INDUSTRIAL_MOTION_CAPTURED frames=",frame)
	await game._quit_cleanly(0)
