extends SceneTree
## Ordinary input-driven return walk, prescribed free look, real GPU/audio clock.
var frames := []
var _queue := []
var _mutex := Mutex.new()
var _semaphore := Semaphore.new()
var _writer := Thread.new()
var _save_failures := 0
const ACTIONS := ["move_left","move_right","move_forward","move_back"]
func _write_frames() -> void:
	while true:
		_semaphore.wait()
		_mutex.lock()
		var item: Array=_queue.pop_front()
		_mutex.unlock()
		if item.is_empty(): return
		if item[0].save_png(item[1])!=OK: _save_failures+=1
func _initialize() -> void:
	Engine.max_fps=60
	call_deferred("run")
func vec(v: Vector3) -> Array: return [v.x,v.y,v.z]
func run() -> void:
	var out := OS.get_environment("SHORE_HYDRA_OUT")
	var duration := 137.0 if OS.get_environment("SHORE_HYDRA_SECONDS").is_empty() else float(OS.get_environment("SHORE_HYDRA_SECONDS"))
	var sequence_seed := 711 if OS.get_environment("SHORE_HYDRA_SEED").is_empty() else int(OS.get_environment("SHORE_HYDRA_SEED"))
	var coast := OS.get_environment("SHORE_HYDRA_VIEW")=="coast"
	var hill := OS.get_environment("SHORE_HYDRA_VIEW")=="hill"
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	_writer.start(_write_frames)
	var warm=load("res://scenes/main.tscn").instantiate(); root.add_child(warm)
	AudioServer.set_bus_mute(0,true)
	for i in 10: await physics_frame
	var warm_tower=warm.get_node("ShoreWorld/LighthouseLandmark")
	warm_tower.persistent_red=true; warm_tower.aftermath_motion.begin(711,true); warm_tower.aftermath_motion.begin_growth(5.2)
	for i in 36:
		warm_tower.aftermath_motion.advance(0.5)
		warm_tower.update_abyss_watch(0.0,Vector3(-20,2,28))
		await RenderingServer.frame_post_draw
	warm.queue_free(); await process_frame
	seed(711)
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	AudioServer.set_bus_mute(0,false)
	game._qa_daylight=0.12
	var player: ShorePlayer=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var tower: ShoreLighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	tower.aftermath_seed=sequence_seed
	var ritual=game.get_node("ShoreRitual")
	var ambience=game.get_node("Ambience")
	for i in 30: await physics_frame
	if AudioServer.get_driver_name()=="Dummy": await game._quit_cleanly(2); return
	# Unity-gain analysis sub-bus only in this harness. Preserve the production
	# Hollow parent and its effects; no gain/normalization or musical remix.
	AudioServer.add_bus(); var audit_bus := AudioServer.bus_count-1
	AudioServer.set_bus_name(audit_bus,"HydraAudit"); AudioServer.set_bus_send(audit_bus,"Hollow")
	for source in ambience._hydra_voices: source.bus="HydraAudit"
	var taps := {}
	for bus_name in ["HydraAudit","Rain","Wind","Hollow"]:
		var bus := AudioServer.get_bus_index(bus_name)
		if bus<0: continue
		var tap := AudioEffectCapture.new(); tap.buffer_length=2.0
		AudioServer.add_bus_effect(bus,tap); taps[bus_name]=tap
	var capture := AudioEffectCapture.new(); capture.buffer_length=2.0
	AudioServer.add_bus_effect(0,capture,0)
	var recorder := AudioEffectRecord.new(); recorder.format=AudioStreamWAV.FORMAT_16_BITS
	AudioServer.add_bus_effect(0,recorder)
	var mute := AudioEffectAmplify.new(); mute.volume_db=-80.0
	AudioServer.add_bus_effect(0,mute) # Downstream only; recorded runtime mix is unchanged.
	recorder.set_recording_active(true)
	var started := Time.get_ticks_usec()
	var next_frame := 0.0
	var peak := 0.0
	var finite := true
	var squares := 0.0
	var samples := 0
	var crossing := {}
	var recovered := -1.0
	# Only the final ritual tick is staged. Recovery, movement and trigger are live.
	ritual._begin(); ritual.age=18.48
	while true:
		await RenderingServer.frame_post_draw
		var elapsed := float(Time.get_ticks_usec()-started)/1000000.0
		var pcm := capture.get_buffer(capture.get_frames_available())
		var bus_levels := {}
		for bus_name in taps:
			var block: PackedVector2Array=taps[bus_name].get_buffer(taps[bus_name].get_frames_available())
			var power := 0.0; var bus_peak := 0.0
			for sample in block:
				power+=sample.length_squared(); bus_peak=maxf(bus_peak,maxf(absf(sample.x),absf(sample.y)))
			bus_levels[bus_name]={"rms":sqrt(power/maxi(1,block.size()*2)),"peak":bus_peak,"samples":block.size(),"discarded":taps[bus_name].get_discarded_frames()}
		for v in pcm:
			finite=finite and v.is_finite()
			peak=maxf(peak,maxf(absf(v.x),absf(v.y))); squares+=v.length_squared(); samples+=2
		if elapsed>=duration: break
		for action in ACTIONS: Input.action_release(action)
		if ritual._hydra_recovered and not game._is_respawning:
			if recovered<0:
				recovered=elapsed
				# Explicit supplemental setup: same fixed coast feet and bearing as
				# V4/V5 views. No actor posing, tracking, FOV change or selected seed.
				if coast: player.position=Vector3(-20,1,28); player.velocity=Vector3.ZERO
				if hill:
					var route=game._world.find_child("HillMaintenanceSteps",true,false)
					player.position=route.route[-1]+Vector3.UP*0.8; player.velocity=Vector3.ZERO
			var age: float=tower.aftermath_motion.age
			var up := smoothstep(0.0,1.2,age)
			var glance := smoothstep(94.0,96.0,age)*(1.0-smoothstep(101.0,104.0,age))
			player.rotation.y=lerpf(PI,PI-2.2,up)+glance*(2.80-(PI-2.2))
			player._camera_pitch=lerpf(-0.04,deg_to_rad(70),up)-glance*deg_to_rad(54)
			# Supplemental ordinary free-look directions, after the unchanged V4 itinerary.
			if age>=108:
				var index := mini(2,int((age-108)/7.0))
				player.rotation.y=[-2.28,-1.83,0.70][index]
				player._camera_pitch=deg_to_rad([30.0,16.0,34.0][index])
			if coast: player.rotation.y=1.35; player._camera_pitch=deg_to_rad(68)
			if hill:
				# Compass-sector free look, independent of all tower motion/state.
				var sector := floorf(maxf(0,age-12)/9.0)
				player.rotation.y=sector*TAU/8.0; player._camera_pitch=deg_to_rad(24)
			if not coast and not hill and ((age>=32 and player.position.z<84.0) or (age>=78 and age<82) or (age>=85 and age<94 and player.position.z<137)):
				var direction := Vector3(game._world.road_center(player.position.z+2.0)-player.position.x,0,2.0).normalized()
				var local := player.basis.inverse()*direction
				for pair in [["move_right",local.x],["move_left",-local.x],["move_back",local.z],["move_forward",-local.z]]:
					if pair[1]>0: Input.action_press(pair[0],pair[1])
		if crossing.is_empty() and tower.aftermath_motion.growth_age>=0:
			crossing={"elapsed":elapsed,"player":vec(player.position),"forward_metres":ritual._hydra_forward_metres,"visible_seconds":ritual._hydra_visible_age,"automatic":true}
		if elapsed<next_frame: continue
		next_frame+=1.0/30.0
		# Never synthesize missed images; retain actual measured frame timestamps.
		if next_frame<elapsed-1.0/30.0: next_frame=elapsed+1.0/30.0
		var name := "frame-%04d.png"%frames.size()
		var captured := root.get_texture().get_image()
		_mutex.lock(); _queue.append([captured,out+"/"+name]); _mutex.unlock(); _semaphore.post()
		var voices := []
		for source in ambience._hydra_voices:
			voices.append({"db":source.volume_db,"pitch":source.pitch_scale,"position":vec(source.global_position),"playing":source.playing})
		var origins := tower.head_render_origins()
		var projection := []
		for origin in origins:
			var pixel := eye.unproject_position(origin)
			projection.append({"xy":[pixel.x,pixel.y],"behind":eye.is_position_behind(origin)})
		var horizon := []
		for i in 8:
			var distant= tower._aftermath._segments[i][-1]
			var point: Vector3=distant.to_global(Vector3(0,tower._aftermath.COMPOSITION[i].z*0.08,0))
			var pixel := eye.unproject_position(point)
			horizon.append({"identity":tower._aftermath.AUTHORED_IDS[i],"xy":[pixel.x,pixel.y],"behind":eye.is_position_behind(point),"joints":tower._aftermath._segment_angles[i].map(func(v): return [v.x,v.y])})
		frames.append({"file":name,"elapsed":elapsed,"motion":tower.aftermath_motion.telemetry(),
			"head_pixels":projection,"horizon_projection":horizon,"bus_levels":bus_levels,
			"camera":[vec(eye.global_basis.x),vec(eye.global_basis.y),vec(eye.global_basis.z),vec(eye.global_position)],
			"player":vec(player.position),"fov":eye.fov,"fade":game._fade_rect.color.a,
			"optical_origins":[vec(origins[0]),vec(origins[1])],"hydra":tower.hydra.metrics(),"voices":voices,"horizon_angles":tower._aftermath._angles.map(func(v): return [v.x,v.y]),
			"vocal_performance":ambience._vocals.telemetry(),"distant_minds":tower._aftermath.telemetry(),"interference":ambience._interference.telemetry(),"hum_db":ambience._aftermath_hum.volume_db,"stress_db":ambience._aftermath_stress.volume_db})
	for action in ACTIONS: Input.action_release(action)
	recorder.set_recording_active(false)
	_mutex.lock(); _queue.append([]); _mutex.unlock(); _semaphore.post()
	_writer.wait_to_finish()
	var recording := recorder.get_recording()
	var saved := recording!=null and recording.save_to_wav(out+"/Master.wav")==OK
	var file=FileAccess.open(out+"/timing.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"frames":frames,"png_save_failures":_save_failures,"audio_saved":saved,"float_mix_finite":finite,
		"pre_limiter_peak":peak,"pre_limiter_rms":sqrt(squares/maxi(1,samples)),"dropped_audio_frames":capture.get_discarded_frames(),
		"recovered_elapsed":recovered,"crossing":crossing,"growth_complete":tower.aftermath_motion.growth==1.0,
		"audio_driver":AudioServer.get_driver_name(),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),
		"seed":sequence_seed,"view":"hill-compass" if hill else ("coast" if coast else "original-road-rim-itinerary"),"duration":duration,"source_commit":OS.get_environment("SHORE_HYDRA_SOURCE"),"viewport":[480,270],"fov":69,
		"audio_analysis":"Unity HydraAudit sub-bus sends to unchanged Hollow parent. Other bus taps do not change signal. No normalization. Hill setup uses existing final landing and fixed compass sectors at pitch24; unmatched supplemental evidence.",
		"setup":"Final ritual tick staged at 18.48 s. Production visible recovery, no movement through age32, automatic birth after 3.8 visible seconds with 5.2-second growth. Ordinary InputMap walk to z84 then stationary through age78, walk age78..82, stop82..85, walk85..94, fixed horizon glance94..104. Supplemental fixed distant bearings -2.28/-1.83/0.70 after age108, seven seconds each, no forced actor states. No actor tracking or FOV changes. Prescribed independent free-look itinerary. Real wall/render/audio clocks; 30Hz requested captures with measured timestamps. Master muted downstream of recording; no gain normalization."},"  ")); file.close()
	print("HYDRA_MOTION_CAPTURED frames=",frames.size()," crossing=",crossing," peak=",peak," dropped=",capture.get_discarded_frames())
	await game._quit_cleanly(0 if saved and finite and peak<1.0 and not crossing.is_empty() and tower.aftermath_motion.growth==1.0 else 2)
