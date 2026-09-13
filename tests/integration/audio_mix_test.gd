extends SceneTree
const OUTPUT_DIR := "res://artifacts/qa/"

## Records the real post-limiter field recordings and first siren during approach.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_DIR)
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player")
	player.set_physics_process(false)
	var progression := game.get_node("ChasmProgression")
	progression.set_process(false)
	var recorder := AudioEffectRecord.new()
	recorder.format = AudioStreamWAV.FORMAT_16_BITS
	var effect_index := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0, recorder)
	recorder.set_recording_active(true)
	var peak := -80.0
	var exploration := game.get_node("ShoreExploration")
	var water_peak_db := -80.0
	var howl_stopped := false
	for second in 36:
		var influence := clampf(float(second) / 12.0, 0.0, 1.0)
		if second==8:
			player.position=Vector3(-36,-3.7,30)
			player.set_physics_process(true)
		elif second<8 or second>=23:
			player.position = Vector3(0, 0.82, lerpf(42, 139, influence))
		if second in [12,18]: exploration._pickup.play()
		progression.force_influence_for_qa(influence)
		await create_timer(1.0).timeout
		if second==20: water_peak_db=exploration._howl.volume_db
		if second==24: howl_stopped=not exploration._howl.playing
		peak = maxf(peak, AudioServer.get_bus_peak_volume_left_db(0, 0))
		peak = maxf(peak, AudioServer.get_bus_peak_volume_right_db(0, 0))
	recorder.set_recording_active(false)
	var recording := recorder.get_recording()
	var code := 0
	if recording != null:
		var maximum := 0.0
		var pcm := recording.data
		for index in range(0, pcm.size(), 2):
			maximum = maxf(maximum, absf(float(pcm.decode_s16(index)) / 32768.0))
		peak = linear_to_db(maximum)
	if recording == null or recording.get_length() < 30.0 or peak > -1.0 or peak < -45.0 or water_peak_db < -10.1 or not howl_stopped:
		push_error("AUDIO_MIX_FAIL missing, clipped or silent recording peak=%.2f" % peak)
		code = 2
	else:
		var result := recording.save_to_wav(OUTPUT_DIR.path_join("coastal-mix.wav"))
		if result != OK:
			code = 2
		print("AUDIO_MIX_%s seconds=%.2f observed_peak_db=%.2f water_peak_db=%.2f exit_stopped=%s" % ["PASS" if code == 0 else "FAIL", recording.get_length(), peak,water_peak_db,str(howl_stopped)])
	AudioServer.remove_bus_effect(0, effect_index)
	await game._quit_cleanly(code)
