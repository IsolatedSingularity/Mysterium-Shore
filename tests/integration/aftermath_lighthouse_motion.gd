extends SceneTree
## Real renderer and audio clock, production recovery. Camera follows a declared
## free-look itinerary, never a look_at recomputed from the moving candidate.
var game: Node3D
var frames := []
func _initialize() -> void:
	Engine.max_fps=60
	call_deferred("run")
func run() -> void:
	var out := OS.get_environment("SHORE_AFTERMATH_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game.set("_qa_daylight",0.12)
	var player=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var tower: ShoreLighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	var ritual=game.get_node("ShoreRitual")
	for i in 30: await physics_frame
	if AudioServer.get_driver_name()=="Dummy": await game._quit_cleanly(2); return
	var capture := AudioEffectCapture.new(); capture.buffer_length=2.0
	AudioServer.add_bus_effect(0,capture,0) # Float mix before the existing limiter.
	var recorder := AudioEffectRecord.new(); recorder.format=AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus_effect(0,recorder)
	var mute := AudioEffectAmplify.new(); mute.volume_db=-80.0
	AudioServer.add_bus_effect(0,mute) # Recording remains upstream, no loud unattended playback.
	recorder.set_recording_active(true)
	var started := Time.get_ticks_usec()
	var next_frame := 0.0
	var peak := 0.0
	var finite := true
	var squares := 0.0
	var samples := 0
	# Stage only the last ritual tick. All completion/fade/respawn paths are live.
	ritual._begin(); ritual.age=18.48
	while true:
		await RenderingServer.frame_post_draw
		var elapsed := float(Time.get_ticks_usec()-started)/1000000.0
		var pcm := capture.get_buffer(capture.get_frames_available())
		for v in pcm:
			finite=finite and v.is_finite()
			peak=maxf(peak,maxf(absf(v.x),absf(v.y))); squares+=v.length_squared(); samples+=2
		if elapsed>=48.0: break
		if not game.get("_is_respawning"):
			var motion_age := tower.aftermath_motion.age
			var pan := smoothstep(10.0,16.0,motion_age)*(1.0-smoothstep(18.0,24.0,motion_age))
			player.rotation.y=PI+lerpf(-2.2,-0.985,pan)
			player.set("_camera_pitch",deg_to_rad(lerpf(30.0,65.0,pan)))
		if elapsed<next_frame: continue
		next_frame=elapsed+1.0/15.0
		var file := "frame-%04d.png"%frames.size()
		root.get_texture().get_image().save_png(out+"/"+file)
		var ambience=game.get_node("Ambience")
		frames.append({"file":file,"elapsed":elapsed,"event":tower.aftermath_motion.telemetry(),
			"joint_angles":Array(tower._spine_angles),"optical":tower.attention_metrics(),
			"camera":str(eye.global_transform),"fov":eye.fov,"fade":game.get("_fade_rect").color.a,
			"hum_db":ambience._aftermath_hum.volume_db,"hum_pitch":ambience._aftermath_hum.pitch_scale,
			"stress_db":ambience._aftermath_stress.volume_db,"player":str(player.position)})
	recorder.set_recording_active(false)
	var recording := recorder.get_recording()
	var saved := recording!=null and recording.save_to_wav(out+"/Master.wav")==OK
	var file=FileAccess.open(out+"/timing.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"frames":frames,"audio_saved":saved,"float_mix_finite":finite,
		"pre_limiter_peak":peak,"pre_limiter_rms":sqrt(squares/maxi(1,samples)),"dropped_audio_frames":capture.get_discarded_frames(),
		"audio_driver":AudioServer.get_driver_name(),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),
		"seed":711,"setup":"Last ritual tick staged at 18.48 s; production recovery then 45 seconds of aftermath; stationary real player and prescribed free-look, no camera tracking of candidate; real wall/audio clock. Master muted after recording."},"  ")); file.close()
	print("AFTERMATH_MOTION_CAPTURED frames=",frames.size()," pre_limiter_peak=",peak," finite=",finite," dropped=",capture.get_discarded_frames())
	await game.call("_quit_cleanly",0 if saved and finite and peak<1.0 else 2)
