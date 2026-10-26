extends SceneTree
## Real-time WASAPI recording. Never use --fixed-fps or Movie Maker here.
var _section := "road"
var _route := "roadside"
func _initialize() -> void:
	Engine.max_fps=60
	run.call_deferred()

func run() -> void:
	var out := OS.get_environment("R6A_OUT")
	assert(not out.is_empty())
	DirAccess.make_dir_recursive_absolute(out+"/frames")
	seed(711)
	var game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while not game.atmosphere_ready: await process_frame
	var p = game._player
	_route=OS.get_environment("R6A_ROUTE")
	if _route.is_empty():_route="roadside"
	p._automated_input=true
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	# Same initial weather, then the production clock runs normally in both takes.
	game._weather.set_qa_weather_clock(1.0 if _route=="weather" else 70.0)
	var recorders: Dictionary={}
	for label in ["Master","RainContacts","Rain","Wind"]:
		var recorder := AudioEffectRecord.new()
		recorder.format=AudioStreamWAV.FORMAT_16_BITS
		AudioServer.add_bus_effect(AudioServer.get_bus_index(label),recorder)
		recorders[label]=recorder
	# Capture actual post-master output before a device-only mute, like existing QA.
	var mute := AudioEffectAmplify.new()
	mute.volume_db=-80.0
	AudioServer.add_bus_effect(0,mute)
	for recorder in recorders.values(): recorder.set_recording_active(true)
	var start := Time.get_ticks_usec()
	var next_image := 0.0
	var next_sample := 0.0
	var frames: Array=[]
	var samples: Array=[]
	var frame_ms: Array=[]
	var previous := start
	var latency := AudioServer.get_output_latency()
	var duration := 64.0 if _route=="expanded" else 32.0
	while true:
		await process_frame
		var now := Time.get_ticks_usec()
		var t := float(now-start)/1000000.0
		frame_ms.append(float(now-previous)/1000.0)
		previous=now
		if t>=duration: break
		# Ordinary player input preserves collision, eye height, bob and footsteps.
		if _route=="weather":
			# Diagnostic change of the existing authority, not a second weather clock.
			p.rotation.y=PI
			if t>=10 and _section!="heavy":
				_section="heavy"
				game._weather.set_qa_weather_clock(70)
		elif _route=="forest-edge":
			if _section!="forest-edge":
				_section="forest-edge"
				p.position=Vector3(game._world.road_center(42)+1,0.82,42)
				p.velocity=Vector3.ZERO;p._camera_pitch=-0.04
			p.rotation.y=-PI/2
			if t>=4 and t<5.2:Input.action_press("move_forward")
			else:Input.action_release("move_forward")
			if t>=20 and t<21.2:Input.action_press("move_back")
			else:Input.action_release("move_back")
		elif _route=="expanded":
			expanded_route(t,game)
		else:
			if t>=4.0 and t<7.4: Input.action_press("move_forward")
			else: Input.action_release("move_forward")
			if t>=23.0 and t<26.4: Input.action_press("move_back")
			else: Input.action_release("move_back")
			p.rotation.y=PI+TAU*clampf((t-11.0)/8.0,0.0,1.0)
		if t>=next_sample:
			next_sample+=0.25
			var voices: Array=[]
			for v in game._ambience.find_children("Rain*","AudioStreamPlayer3D",true,false)+game._ambience.find_children("FoliageWind*","AudioStreamPlayer3D",true,false):
				voices.append({"name":v.name,"position":[v.global_position.x,v.global_position.y,v.global_position.z],"gain_db":v.volume_db,"playing":v.playing})
			var patches: Dictionary={}
			if game._ambience._weather_contacts.has_method("telemetry"):
				patches=game._ambience._weather_contacts.telemetry()
			samples.append({"time":t,"section":_section,"player":[p.position.x,p.position.y,p.position.z],"yaw":p.rotation.y,"weather":game._weather.get_state(),"voices":voices,"patches":patches,"foliage":game._ambience._foliage_wind.telemetry(),"process_seconds":Performance.get_monitor(Performance.TIME_PROCESS),"audio_output_latency_seconds":latency})
		if t>=next_image:
			next_image+=1.0/12.0
			await RenderingServer.frame_post_draw
			var image_time := float(Time.get_ticks_usec()-start)/1000000.0
			var path := "frames/%05d.png"%frames.size()
			root.get_texture().get_image().save_png(out+"/"+path)
			frames.append({"time":image_time,"path":path})
	for action in ["move_forward","move_back"]: Input.action_release(action)
	for label in recorders:
		recorders[label].set_recording_active(false)
		var recording: AudioStreamWAV=recorders[label].get_recording()
		assert(recording!=null and recording.get_length()>30.0)
		assert(recording.save_to_wav(out+"/"+label+".wav")==OK)
	var report := {"engine":Engine.get_version_info(),"driver":AudioServer.get_driver_name(),"mix_rate":AudioServer.get_mix_rate(),"viewport":str(root.content_scale_size),"fov":p.get_node("FirstPersonCamera").fov,"startup":game.atmosphere_startup_report,"frames":frames,"samples":samples,"frame_ms":frame_ms,"duration":duration,"route":_route,"limit":"Roadside uses ordinary input. Expanded review uses declared cuts to normal player positions at shore, boat and forest, then real physics/input. Real clocks; PNG readback adds capture cost. Child buses precede Environment. Master follows limiter, precedes device-only mute. No listening claim."}
	FileAccess.open(out+"/capture.json",FileAccess.WRITE).store_string(JSON.stringify(report,"  "))
	print("R6A_ROADSIDE_CAPTURE_COMPLETE ",out)
	await game._quit_cleanly(0)

func expanded_route(t: float,game: Node3D) -> void:
	var p=game._player
	var part := "shore" if t<20 else ("boat" if t<40 else "forest")
	if _section!=part:
		_section=part
		Input.action_release("move_forward");Input.action_release("move_back")
		p.velocity=Vector3.ZERO
		if part=="shore":
			p.position=Vector3(-20,game._world.get_node("Terrain").ground.height(-20,28)+0.82,28)
			p.rotation.y=PI/2;p._camera_pitch=-0.08
		elif part=="boat":
			p.position=game._world.get_node("Ocean")._boat.to_global(Vector3(0,1.35,0.7))
			p.rotation.y=PI/2;p._camera_pitch=-0.12
		else:
			var x: float=game._world.road_center(42)+12
			p.position=Vector3(x,game._world.get_node("Terrain").ground.height(x,42)+0.82,42)
			p.rotation.y=-PI/2;p._camera_pitch=-0.04
	if part=="shore":
		p.rotation.y=PI/2+TAU*clampf((t-7)/8,0,1)
	elif part=="boat":
		p.rotation.y=PI/2+TAU*clampf((t-27)/8,0,1)
	else:
		# Walk from forest toward the open road, then back. No invented roof.
		if t>=45 and t<48:Input.action_press("move_back")
		else:Input.action_release("move_back")
		if t>=54 and t<57:Input.action_press("move_forward")
		else:Input.action_release("move_forward")
