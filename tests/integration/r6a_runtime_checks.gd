extends SceneTree
## Bounded real-game mix/state and walking probe. No art judgement or full route QA.
var failures: Array[String]=[]
var game: Node3D
var report: Dictionary={}
func _initialize() -> void:run.call_deferred()
func check(ok: bool,message: String) -> void:
	if not ok:failures.append(message);push_error(message)
func sample(label: String,seconds: float) -> void:
	var start := Time.get_ticks_usec()
	var last := start
	var frames: Array[float]=[]
	var patch_times: Array[float]=[]
	while Time.get_ticks_usec()-start<seconds*1000000:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		frames.append((now-last)/1000.0);last=now
		patch_times.append(float(game._ambience._weather_contacts.telemetry().physics_usec))
	frames.sort();patch_times.sort()
	report[label]={"frames":frames.size(),"p95_ms":frames[ceili(frames.size()*.95)-1],"p99_ms":frames[ceili(frames.size()*.99)-1],"max_ms":frames[-1],"patch_update_p95_usec":patch_times[ceili(patch_times.size()*.95)-1],"rain":game._ambience._rain.volume_db,"wind":game._ambience._wind.volume_db,"weather":game._weather.get_state(),"patches":game._ambience._weather_contacts.telemetry(),"foliage":game._ambience._foliage_wind.telemetry()}
func run() -> void:
	Engine.max_fps=0;seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var p=game._player
	p._automated_input=true
	var ambience=game._ambience
	var field=ambience._weather_contacts._field
	if "--perf-only" in OS.get_cmdline_user_args():
		await create_timer(2).timeout
		print("R6A_TIMING_BEGIN")
		for label in ["walking-first","walking-warm"]:
			game._debug_respawn();await create_timer(.5).timeout
			Input.action_press("move_forward")
			await sample(label,4)
			Input.action_release("move_forward")
		print("R6A_TIMING_END")
		report.limits="Normal 480x270 Compatibility renderer, uncapped; no screenshots, recording, encoding or other task CPU work during windows. First/warm walking after startup; not cache-disabled GPU cold start. Patch times are main-thread scheduling, not audio CPU."
		FileAccess.open("res://artifacts/r6a-outdoor-audio/isolated-performance.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
		await game._quit_cleanly(0)
		return
	check(AudioServer.get_bus_send(AudioServer.get_bus_index("RainContacts"))=="Environment","impact bus ownership")
	check(AudioServer.get_bus_send(AudioServer.get_bus_index("Wind"))=="Environment","wind bus ownership")
	game._weather.set_qa_weather_clock(1)
	await create_timer(2).timeout
	await sample("lull",3)
	game._weather.set_qa_weather_clock(70)
	await create_timer(2).timeout
	await sample("heavy",3)
	check(report.heavy.rain>report.lull.rain+4,"shared weather raises rain promptly")
	check(report.heavy.wind>report.lull.wind+2,"shared weather raises wind promptly")
	for pass_id in ["walking-first","walking-warm"]:
		game._debug_respawn()
		await create_timer(.5).timeout
		Input.action_press("move_forward")
		await sample(pass_id,4)
		Input.action_release("move_forward")
	# Verify the existing director's hush/cancel arbitration, not a second owner.
	ambience.set_ritual_mix(0)
	await process_frame;await process_frame
	check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Environment"))<=-17.9,"ritual hush covers new physical sources")
	ambience.set_ritual_mix(-1)
	await process_frame;await process_frame
	check(is_zero_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Environment"))),"ritual cancellation restores Environment")
	check(ambience._flood_flow.volume_db<=-79.9 and not ambience._siren.playing,"cancel clears ritual flow and siren")
	# Use real submerged coordinates. Physics runs long enough to establish water
	# state, then hold position while the normal camera water classifier still runs.
	p.position=Vector3(-35,-7,28);p.velocity=Vector3.ZERO
	for i in 8:await physics_frame
	p.set_physics_process(false)
	await create_timer(4).timeout
	check(p.camera_water_depth>0,"submerged coordinate classified underwater")
	for slot in field.slots:check(float(slot.gain)<.0001,"submerged impact fades")
	for slot in ambience._foliage_wind.slots:check(float(slot.gain)<.0001,"submerged foliage fades")
	game._debug_respawn()
	await create_timer(4).timeout
	check(p.camera_water_depth<=0,"debug reset emerges")
	check(ambience._score.active.is_empty(),"score resets at road")
	check(field.telemetry().active<=12 and field.max_queries<=4,"bounded physical rain pool")
	check(ambience._foliage_wind.slots.size()==4 and ambience._foliage_wind.max_queries<=1,"bounded foliage pool")
	var active := false
	for slot in field.slots:
		if slot.gain>.001:active=true
	check(active,"reset restores outdoor rain")
	report.failures=failures
	report.startup=game.atmosphere_startup_report
	report.engine=Engine.get_version_info()
	report.adapter=RenderingServer.get_video_adapter_name()
	report.audio_driver=AudioServer.get_driver_name()
	report.limits="Uncapped normal renderer, no screenshots/readback in timed windows. First/warm walking after normal startup, not cold GPU certification. Patch CPU only; no audio-thread CPU measurement. Does not execute full Hydra/organ encounters."
	FileAccess.open("res://artifacts/r6a-outdoor-audio/runtime-checks.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("R6A_RUNTIME_","PASS" if failures.is_empty() else "FAIL",failures)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
