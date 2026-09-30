extends SceneTree
var failed := false
func _initialize() -> void:
	# Real-time mixer acceptance: yield CPU between frames, never fixed FPS.
	Engine.max_fps=60
	call_deferred("run")
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	var recorder := AudioEffectRecord.new()
	recorder.format=AudioStreamWAV.FORMAT_16_BITS
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,recorder)
	# Use WASAPI for a hardware-paced clock. Dummy drifts under DSP load.
	# Mute only after recording the unchanged production post-limiter signal.
	var silence := AudioEffectAmplify.new()
	silence.volume_db=-80.0
	AudioServer.add_bus_effect(0,silence)
	var hollow := AudioServer.get_bus_index("Hollow")
	var pan_record := AudioEffectRecord.new()
	pan_record.format=AudioStreamWAV.FORMAT_16_BITS
	var pan_slot := AudioServer.get_bus_effect_count(hollow)
	AudioServer.add_bus_effect(hollow,pan_record)
	player.position=ocean._boat.global_position+Vector3(3,1.0,0)
	player._camera_pitch=0.0
	player.get_node("FirstPersonCamera").rotation=Vector3.ZERO
	var voice := ocean._boat.get_node("HoodedPassenger/PassengerBreathing") as AudioStreamPlayer3D
	pan_record.set_recording_active(true)
	recorder.set_recording_active(true)
	for yaw in [0.0,PI]:
		player.rotation.y=yaw
		voice.play(0.5)
		await create_timer(3.0).timeout
	pan_record.set_recording_active(false)
	pan_record.get_recording().save_to_wav("res://artifacts/qa/refinement/passenger-panning.wav")
	AudioServer.remove_bus_effect(hollow,pan_slot)
	# Record real-time acquisition, then the full 42-second response and recovery.
	player.position=Vector3(0,0.85,139)
	game.get_node("ChasmProgression").force_influence_for_qa(0.68)
	await create_timer(9.5).timeout
	var relic: Node3D=ocean.signals.red.node
	player.position=ocean.signals.red.interaction.global_position+Vector3(0,0,-2)
	player.velocity=Vector3.ZERO
	player.set_physics_process(true)
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin").awaken()
	await create_timer(ShoreExperience.RITUAL_SECONDS+5.0).timeout
	recorder.set_recording_active(false)
	var mix := recorder.get_recording()
	var peak := 0.0
	var pcm := mix.data
	for i in range(0,pcm.size(),2): peak=maxf(peak,absf(pcm.decode_s16(i)/32768.0))
	if mix.get_length()<61.0 or peak>=0.892 or peak<0.01:
		failed=true
		push_error("POLISH_AUDIO_FAIL silent, incomplete or clipped mix")
	mix.save_to_wav("res://artifacts/qa/refinement/climax-mix.wav")
	AudioServer.remove_bus_effect(0,slot+1)
	AudioServer.remove_bus_effect(0,slot)
	print("POLISH_AUDIO_","FAIL" if failed else "PASS"," seconds=",mix.get_length()," peak_dbfs=",linear_to_db(peak))
	await game._quit_cleanly(2 if failed else 0)
