extends SceneTree

const MainScript := preload("res://src/core/main.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in 60:
		await process_frame
	var weather := game.find_child("WeatherDirector", true, false)
	var ambience := game.find_child("Ambience", true, false)
	var progression := game.find_child("ChasmProgression", true, false)
	var player := game.find_child("Player", true, false)
	if weather == null or ambience == null or progression == null or player == null:
		_fail("runtime directors did not start")
		return
	var expected := [[1.0, "CALM"], [5.0, "BUILDING"], [10.0, "SQUALL"], [15.0, "CLEARING"]]
	for spec in expected:
		weather.set_qa_weather_clock(float(spec[0]))
		for _frame in 8:
			await process_frame
		var state: Dictionary = weather.get_state()
		if state.get("weather_state") != spec[1]:
			_fail("runtime weather state mismatch at %.1fs: %s" % [float(spec[0]), String(state.get("weather_state"))])
			return
	var daylight_before := float(game.get_daylight_for_qa())
	game._cycle_time = game._cycle_duration * 0.50
	for _frame in 3:
		await process_frame
	var daylight_after := float(game.get_daylight_for_qa())
	if daylight_after - daylight_before < 0.30:
		_fail("runtime day/night state did not change")
		return
	player.set_physics_process(false)
	player.global_position.z = 139.0
	progression.force_influence_for_qa(1.0)
	for _frame in 8:
		await process_frame
	var pressure_before := float((ambience.get_drone_telemetry() as Dictionary)["pressure"])
	await create_timer(15.0).timeout
	var telemetry: Dictionary = ambience.get_drone_telemetry()
	var pressure_after := float(telemetry["pressure"])
	var actual_volume_after := float(telemetry["volume_db"])
	if pressure_after <= pressure_before or pressure_after < 0.75 or actual_volume_after < -10.5:
		_fail("runtime drone pressure did not keep rising: %.3f -> %.3f" % [pressure_before, pressure_after])
		return
	print("TIME_SEQUENCE_PASS weather=4_states daylight_delta=%.2f drone_pressure=%.2f->%.2f" % [daylight_after - daylight_before, pressure_before, pressure_after])
	for node in game.find_children("*", "AudioStreamPlayer", true, false):
		var audio := node as AudioStreamPlayer
		audio.stop()
		audio.stream = null
	for node in game.find_children("*", "AudioStreamPlayer3D", true, false):
		var spatial_audio := node as AudioStreamPlayer3D
		spatial_audio.stop()
		spatial_audio.stream = null
	game.queue_free()
	for _frame in 30:
		await process_frame
	ShoreResourceCatalog.clear_for_tests()
	quit(0)


func _fail(message: String) -> void:
	push_error("TIME_SEQUENCE_FAIL " + message)
	quit(2)
