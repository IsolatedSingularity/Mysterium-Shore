extends SceneTree
const OUTPUT_DIR := "res://artifacts/qa/"
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var weather := game.get_node("WeatherDirector")
	var ambience := game.get_node("Ambience")
	var initial: float = game.get_daylight_for_qa()
	var failed := false
	for second in 22:
		await create_timer(1.0).timeout
		var state: Dictionary = weather.get_state()
		var audio_state: Dictionary = ambience.get_audio_telemetry()
		# The approved remaster restores foreground rain; require continuous playback and its dry-land gain range.
		if state.rain_intensity < 0.40 or not audio_state.rain_playing or audio_state.rain_db < -16.1 or audio_state.rain_db > -9.9:
			failed = true
			push_error("TIME_SEQUENCE_FAIL rain disappeared")
		if second in [0,9,20] and DisplayServer.get_name() != "headless":
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(OUTPUT_DIR.path_join("opening-%02d.png" % second))
	var final: float = game.get_daylight_for_qa()
	var audio: Dictionary = ambience.get_audio_telemetry()
	if initial-final < 0.55 or audio.siren_count != 1:
		failed = true
		push_error("TIME_SEQUENCE_FAIL lighting transition or initial siren absent")
	if game.find_child("EscalatingAbyssOST",true,false) != null:
		failed = true
	print("TIME_SEQUENCE_%s initial=%.2f final=%.2f rain=continuous sirens=%d" % ["FAIL" if failed else "PASS",initial,final,audio.siren_count])
	await game._quit_cleanly(2 if failed else 0)
