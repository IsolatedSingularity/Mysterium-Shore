extends "res://tests/integration/water_response_preview.gd"
## Real wall/audio clock, production quick-jump route; diagnostic views are separate.
const BASELINE_SHADERS := {"ocean":"res://docs/reviews/r2-climax/baseline-ocean.gdshader.txt","red":"res://docs/reviews/r2-climax/baseline-red.gdshader.txt"}
var recorders: Array[AudioEffectRecord]=[]
var audio_labels := ["Master","Environment","Score","Ritual","WaterBody","Maritime","Rain","Wind"]
var ritual_capture: AudioEffectCapture
var ritual_pcm := PackedVector2Array()
var started_usec := 0
var next_capture := 0.0
var timed_frames := []
func _initialize() -> void:
	Engine.max_fps=60
	call_deferred("run")
func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	RenderingServer.frame_pre_draw.connect(record_render)
	for i in 30: await physics_frame
	if OS.get_environment("SHORE_CLIMAX_AFTERMATH")=="1":
		start_audio(); active=true; stage="aftermath-pan-diagnostic"
		game._debug_respawn()
		var lighthouse := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
		lighthouse.persistent_red=true
		for i in 180:
			player.rotation.y=lerpf(-2.7,0.4,float(i)/179.0)
			player._camera_pitch=deg_to_rad(30)
			await advance(6)
		await finish(); return
	if OS.get_environment("SHORE_CLIMAX_STILLS")=="1":
		await interface_views(); await finish(); return
	start_audio()
	player.position=basin.approach[0]+Vector3.UP*0.84; player.velocity=Vector3.ZERO
	look(basin.approach[-1]+Vector3.UP*15)
	active=true; stage="landing"; await advance(45)
	await go(basin.approach[1])
	var inward: Vector3=(basin.approach[5]-basin.approach[2]).normalized(); inward.y=0; inward=inward.normalized()
	await go(basin.approach[2]-inward*0.35)
	# Jump diagonally clear of the stair side, rather than landing on its ramp
	# and mistaking the later walking water entry for an airborne crossing.
	var across := Vector3(-inward.z,0,inward.x)
	stage="jump"; look(basin.approach[2]+inward*10+across*14+Vector3.DOWN*3)
	Input.action_press("sprint"); Input.action_press("move_forward"); Input.action_press("swim")
	await advance(2); Input.action_release("swim")
	await advance(180); Input.action_release("sprint"); Input.action_release("move_forward")
	check(first_under,"jump did not actually submerge camera")
	stage="deep-approach"
	await go(basin.approach[5]+inward*5)
	for i in 660:
		if max_depth>7.0: break
		await advance(1)
	var binding: Node3D=ocean.signals.red.interaction
	var outward: Vector3=basin.approach[2]-binding.global_position; outward.y=0; outward=outward.normalized()
	await go(binding.global_position+outward*1.65)
	look(binding.global_position); await advance(12)
	check(eye.global_position.distance_to(binding.global_position)<2.5,"binding unreachable")
	stage="binding"
	Input.action_press("interact"); await advance(2); Input.action_release("interact")
	check(ritual.age>=0 and ocean.signals.red.collected,"E failed")
	stage="lift"; look(Vector3(0,30,196))
	await advance(int((ShoreExperience.RITUAL_SECONDS+3.0)*60))
	stage="aftermath"
	for i in 120:
		player.rotation.y=lerpf(-2.7,0.4,float(i)/119.0)
		player._camera_pitch=deg_to_rad(30)
		await advance(6)
	stage="recovery"
	var key := InputEventKey.new(); key.physical_keycode=KEY_R; key.pressed=true
	Input.parse_input_event(key); await advance(45); check_reset()
	check(max_depth>6.8,"no approximately 7 m ordinary depth")
	await finish()

func start_audio() -> void:
	check(AudioServer.get_driver_name()!="Dummy","real audio driver required")
	for label in audio_labels:
		var recorder := AudioEffectRecord.new()
		recorder.format=AudioStreamWAV.FORMAT_16_BITS
		var source_bus := AudioServer.get_bus_index(label)
		if label=="Master":
			AudioServer.add_bus_effect(source_bus,recorder)
		else:
			# Godot bus effects precede the bus fader. A unity-gain downstream
			# tap captures the actual post-fader contribution without solo/mute.
			var destination := AudioServer.get_bus_send(source_bus)
			AudioServer.add_bus(source_bus)
			AudioServer.set_bus_name(source_bus,"QAOutput"+label)
			AudioServer.set_bus_send(source_bus,destination)
			AudioServer.add_bus_effect(source_bus,recorder)
			AudioServer.set_bus_send(AudioServer.get_bus_index(label),"QAOutput"+label)
		recorders.append(recorder)
	# Float capture preserves transient headroom above 0 dB on the pre-limiter
	# Ritual contribution; AudioEffectRecord's 16-bit export would truncate it.
	ritual_capture=AudioEffectCapture.new(); ritual_capture.buffer_length=8.0
	AudioServer.add_bus_effect(AudioServer.get_bus_index("QAOutputRitual"),ritual_capture)
	# Capture the actual Master before muting device playback during unattended QA.
	var mute := AudioEffectAmplify.new(); mute.volume_db=-80
	AudioServer.add_bus_effect(0,mute)
	for recorder in recorders: recorder.set_recording_active(true)
	started_usec=Time.get_ticks_usec()

func advance(count: int) -> void:
	var until := Time.get_ticks_usec()+int(float(count)/60.0*1000000.0)
	while Time.get_ticks_usec()<until:
		await RenderingServer.frame_post_draw
		if ritual_capture!=null: ritual_pcm.append_array(ritual_capture.get_buffer(ritual_capture.get_frames_available()))
		if rendered.is_empty(): continue
		var elapsed := float(Time.get_ticks_usec()-started_usec)/1000000.0
		var s := rendered.duplicate(true)
		s["elapsed"]=elapsed
		var ambience := game.get_node("Ambience")
		s["audio"]={"response_playing":basin._response.playing,"response_position":basin._response.get_playback_position(),"response_length":basin._response.stream.get_length(),"filter_hz":ambience._water_filter.cutoff_hz,"score_bus_db":AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Score")),"score_active":ambience._score.active,"score_events":ambience._score.events.duplicate(true)}
		var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
		s["crown_render"]=str(tower._watch_origin.global_position)
		s["pressure"]=tower.finale_pressure
		if ritual.get("_breakoff")!=null: s["breakoff"]=ritual._breakoff.telemetry()
		samples.append(s); max_depth=maxf(max_depth,float(s.raw_depth))
		if s.raw_depth>0: first_under=true
		if elapsed>=next_capture:
			var label := "motion-%05d"%timed_frames.size()
			root.get_texture().get_image().save_png(out+"/"+label+".png")
			timed_frames.append({"file":label+".png","elapsed":elapsed,"stage":stage,"ritual_age":ritual.age})
			next_capture=elapsed+1.0/15.0
		frame_index+=1

func interface_views() -> void:
	player.set_physics_process(false); ritual.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	Engine.time_scale=0; game.process_mode=Node.PROCESS_MODE_DISABLED
	for medium in ["ocean","red"]:
		for depth in [-0.5,0.5,3.0,7.0]:
			ritual.reset_effects(); ocean._clock=48; ocean._physics_process(0)
			var at := Vector3(-80,0,35) if medium=="ocean" else Vector3(22,0,211)
			var level := ShoreSeaState.height(at,48.0,ocean._wind) if medium=="ocean" else ShoreRedSeaState.height(at,48.0)
			at.y=level-depth
			player.position=at-Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
			eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
			look(at+Vector3(-25,35,20) if medium=="ocean" else Vector3(0,0,196))
			player._update_head_bob(0,0,0)
			eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
			var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
			tower.update_abyss_watch(0 if medium=="ocean" else 1,eye.global_position); tower._process(0)
			game._process(0); basin._physics_process(0)
			game.get_node("WeatherDirector")._clock=48; game.get_node("WeatherDirector")._process(0)
			active=true; stage=medium+"-"+str(depth)
			for i in 4: await RenderingServer.frame_post_draw
			check(absf(player.camera_water_depth-maxf(0,depth))<0.001,"fixed diagnostic depth")
			save_image(stage,root.get_texture().get_image(),rendered)
			var surface_material: ShaderMaterial=ocean._water_material if medium=="ocean" else basin.get_node("RedWater").material_override
			var new_shader := surface_material.shader
			var underside := surface_material.next_pass
			var old_shader := Shader.new()
			old_shader.code=FileAccess.get_file_as_string(BASELINE_SHADERS[medium])
			surface_material.shader=old_shader; surface_material.next_pass=null; surface_material.render_priority=0
			for i in 4: await RenderingServer.frame_post_draw
			save_image(stage+"-baseline-shader",root.get_texture().get_image(),rendered)
			surface_material.shader=new_shader; surface_material.next_pass=underside; surface_material.render_priority=0
	# Frozen same-state shader-only controls, using bytes from the starting commit.
	for medium in ["ocean","red"]:
		var at := Vector3(-80,0,35) if medium=="ocean" else Vector3(22,0,211)
		var level := ShoreSeaState.height(at,48.0,ocean._wind) if medium=="ocean" else ShoreRedSeaState.height(at,48.0)
		player.position=Vector3(at.x,level+3-ShorePlayer.CAMERA_EYE_HEIGHT,at.z)
		look(Vector3(at.x-15,level-4,at.z+12)); player._update_head_bob(0,0,0)
		var material: ShaderMaterial=ocean._water_material if medium=="ocean" else basin.get_node("RedWater").material_override
		var original_shader := material.shader
		var original_priority := material.render_priority
		var original_next := material.next_pass
		for variant in ["candidate","baseline"]:
			if variant=="baseline":
				var old := Shader.new()
				old.code=FileAccess.get_file_as_string(BASELINE_SHADERS[medium])
				material.shader=old; material.next_pass=null; material.render_priority=0
			game._process(0); basin._physics_process(0); game.get_node("WeatherDirector")._process(0)
			active=true; stage=medium+"-above-down-"+variant
			for i in 4: await RenderingServer.frame_post_draw
			save_image(stage,root.get_texture().get_image(),rendered)
		material.shader=original_shader; material.next_pass=original_next; material.render_priority=original_priority
	active=false; Engine.time_scale=1

func finish() -> void:
	active=false
	var trace := FileAccess.open(out+"/timing.json",FileAccess.WRITE)
	trace.store_string(JSON.stringify({"frames":timed_frames,"audio_driver":AudioServer.get_driver_name(),"samples":samples},"  ")); trace.close()
	for recorder in recorders: recorder.set_recording_active(false)
	await create_timer(0.1).timeout
	for i in recorders.size():
		recorders[i].get_recording().save_to_wav(out+"/"+audio_labels[i]+".wav")
	if ritual_capture!=null:
		ritual_pcm.append_array(ritual_capture.get_buffer(ritual_capture.get_frames_available()))
		check(ritual_capture.get_discarded_frames()==0,"float capture overrun")
		var pcm := FileAccess.open(out+"/Ritual-float.wav",FileAccess.WRITE)
		var data := ritual_pcm.to_byte_array()
		pcm.store_string("RIFF"); pcm.store_32(36+data.size()); pcm.store_string("WAVEfmt ")
		pcm.store_32(16); pcm.store_16(3); pcm.store_16(2)
		pcm.store_32(int(AudioServer.get_mix_rate())); pcm.store_32(int(AudioServer.get_mix_rate())*8)
		pcm.store_16(8); pcm.store_16(32); pcm.store_string("data"); pcm.store_32(data.size())
		pcm.store_buffer(data); pcm.close()
	var f := FileAccess.open(out+"/timing.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames":timed_frames,"audio_driver":AudioServer.get_driver_name(),"samples":samples},"  ")); f.close()
	var report := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"audio_driver":AudioServer.get_driver_name(),"passed":not failed,"frames":records,"max_depth":max_depth,"clock_policy":"Real WASAPI/wall clock for route and recordings, 60 Hz physics; frame timestamps in timing.json. Stills mode is frozen/relocated and Dummy, not audio evidence. No subjective listening claimed."},"  ")); report.close()
	print("CLIMAX_PREVIEW_","FAIL" if failed else "PASS"," frames=",frame_index," depth=",max_depth)
	await game._quit_cleanly(2 if failed else 0)
