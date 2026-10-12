extends SceneTree
## Fixed-camera comparisons, followed by actual production-controller transport.
var game: Node3D
var player: ShorePlayer
var eye: Camera3D
var ritual: Node
var basin: Node3D
var ocean: ShoreOcean
var out: String
var records := []
var failed := false

func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	if not ok: failed=true; push_error("FLOOD_PREVIEW_FAIL "+why)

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
	player.set_physics_process(false); ritual.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	for i in 30: await process_frame
	Engine.time_scale=0; game.process_mode=Node.PROCESS_MODE_DISABLED
	if OS.get_environment("SHORE_FINALE_ONLY")=="1":
		var reference: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://docs/reviews/r1-seventh/manifest.json"))
		var frame: Dictionary=reference.frames.filter(func(f): return f.file=="after-05-finale.png")[0]
		set_state(37.0*ShoreExperience.RITUAL_SECONDS/42.0,frame.camera,48.0)
		await capture("r1-finale"); await capture("r1-finale-repeat")
		var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
		file.store_string(JSON.stringify({"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"camera_source":"docs/reviews/r1-seventh/manifest.json:after-05-finale.png","renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"frames":records},"  ")); file.close()
		Engine.time_scale=1; await game._quit_cleanly(2 if failed else 0); return
	# Exact transforms from the previous R2 packet, with normalized ritual age.
	var old: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://docs/reviews/r2-chasm-water/manifest.json"))
	for frame in old.frames:
		if frame.variant!="after" or frame.diagnostic: continue
		var state: Dictionary=frame.state
		var age: float=state.ritual_age
		set_state(age*ShoreExperience.RITUAL_SECONDS/42.0 if age>=0 else age,state.camera,11.0+maxf(age,0))
		await capture(frame.view)
	# Added fixed views, identical baseline/candidate camera and wave clock.
	for view in [
		["05-shallow",19.0,Vector3(8,-103.9,188),Vector3(6,-104,199)],
		["06-deep",19.0,Vector3(8,-109,188),Vector3(6,-110,199)],
		["07-near-surge",19.0,Vector3(8,-103.0,188),Vector3(6,-103.5,199)],
		["08-finale",37.0,Vector3(60,-98,245),Vector3(0,50,196)]]:
		eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT; eye.rotation=Vector3.ZERO
		game._frame_target(view[2],view[3])
		set_state(view[1]*ShoreExperience.RITUAL_SECONDS/42.0,camera_array(),11.0+view[1])
		await capture(view[0])
	# Absolute-time comparison in the same mid-rise camera as the normalized pair.
	var mid: Dictionary=old.frames.filter(func(f): return f.file=="after-02-route-rise-12.png")[0].state
	set_state(19.0,mid.camera,30.0); await capture("09-absolute-19s")
	if OS.get_environment("SHORE_STILLS_ONLY")=="1":
		var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
		file.store_string(JSON.stringify({"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"frames":records},"  ")); file.close()
		Engine.time_scale=1; await game._quit_cleanly(2 if failed else 0); return
	# Real-time wave simulation, fixed gallery camera; no camera movement.
	set_state(17.0*ShoreExperience.RITUAL_SECONDS/42.0,mid.camera,28.0)
	game.process_mode=Node.PROCESS_MODE_INHERIT; Engine.time_scale=1
	ritual.set_physics_process(true)
	for tick in 241:
		await physics_frame
		if tick%4==0: await capture_live("wave-%03d"%(tick/4))
	# Reset and interact at the real binding; subsequent camera translation is
	# produced exclusively by the controller/collision/water, without held swim.
	game._debug_respawn(); ritual.completed=false
	player.position=basin.approach[-1]+Vector3(0,1.49,-1.5); player.velocity=Vector3.ZERO
	for i in 30: await physics_frame
	var binding: Node3D=ocean.signals.red.interaction
	var offset := binding.global_position-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	Input.action_press("interact")
	for i in 2: await physics_frame
	Input.action_release("interact")
	check(basin.response_count==1 and ritual.age>=0,"interaction did not begin")
	var start_y := player.position.y
	var start_tick := Engine.get_physics_frames()
	var trigger_seconds := -1.0
	var max_y := start_y
	var max_rise := 0.0
	var crossings := 0
	var was_under := false
	var trajectory := []
	for tick in int((ShoreExperience.RITUAL_SECONDS+3.0)*60):
		await physics_frame
		if ritual.phase=="recovery" and trigger_seconds<0:
			trigger_seconds=float(Engine.get_physics_frames()-start_tick)/60.0
		max_rise=maxf(max_rise,ShoreRedSeaState.rise)
		if ritual.age>=0: max_y=maxf(max_y,player.position.y)
		var under := player.underwater_depth>0.1
		if under!=was_under: crossings+=1
		was_under=under
		if tick%4==0:
			trajectory.append(snapshot())
			await capture_live("lift-%03d"%(tick/4))
	check(absf(trigger_seconds-ShoreExperience.RITUAL_SECONDS)<0.08,"completion timing")
	check(max_y-start_y>15.0 and max_rise>23.99,"actual player lift / 24m rise")
	check(ritual.recovery_count==1 and ritual.completed,"exactly-once completion")
	check_reset()
	# One mid-flood cancel smoke, not the deferred phase matrix.
	ritual.completed=false; ritual._begin(); ritual._physics_process(ShoreExperience.RITUAL_SECONDS*0.5)
	game._debug_respawn(); game._debug_respawn()
	for i in 4: await physics_frame
	check_reset()
	# A declared submerged swim-space start shows actual surface crossing under
	# the same carrier. No frame-by-frame camera placement or forced aiming.
	player.position=Vector3(30,-116.8,220); player.velocity=Vector3.ZERO
	player.rotation.y=0; player._camera_pitch=0.12
	ritual._begin()
	var crossing_states := []
	var crossed_out := false
	var submerged_seen := false
	for tick in 601:
		await physics_frame
		if player.underwater_depth>0.3: submerged_seen=true
		if submerged_seen and player.underwater_depth<0.03: crossed_out=true
		if tick%4==0:
			crossing_states.append(snapshot())
			await capture_live("crossing-%03d"%(tick/4))
	check(submerged_seen and crossed_out,"carrier did not cross surface from submerged start")
	check(absf(player._camera_pitch-0.12)<0.00001,"ritual overwrote free-look pitch")
	game._debug_respawn()
	for i in 4: await physics_frame
	check_reset()
	var manifest := {"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"viewport":[480,270],"seed":711,"ritual_seconds":ShoreExperience.RITUAL_SECONDS,"gain":ShoreRedSeaState.GAIN,"trigger_seconds":trigger_seconds,"actual_lift_m":max_y-start_y,"max_rise":max_rise,"surface_crossings":crossings,"submerged_start_crossed":crossed_out,"audio_pitch_scale":basin._response.pitch_scale,"audio_retimed_length_seconds":basin._response.stream.get_length()/basin._response.pitch_scale,"frames":records,"trajectory":trajectory,"crossing_trajectory":crossing_states,"passed":not failed,"clock_policy":"Fixed stills: frozen TIME after 30 frame warmup, explicit wave/weather clocks, matched historical camera. Motion: real 60Hz production simulation, 15fps capture; clocks/eyes recorded. Lift starts with relocated actual interaction, never staged camera translation. Separate crossing clip starts in declared submerged swim space and uses actual controller. Audio driver Dummy; no listening claim."}
	var f := FileAccess.open(out+"/manifest.json",FileAccess.WRITE); f.store_string(JSON.stringify(manifest,"  ")); f.close()
	print("FLOOD_PREVIEW_","FAIL" if failed else "PASS"," trigger=",trigger_seconds," lift=",max_y-start_y," crossings=",crossings)
	await game._quit_cleanly(2 if failed else 0)

func check_reset() -> void:
	check(ShoreRedSeaState.rise==0 and ShoreRedSeaState.agitation==0 and player.forced_upflow==0 and player.ritual_shake==0,"residual physical flood")
	check(player.underwater_depth==0 and not player.is_in_red_water and player.is_physics_processing(),"residual immersion/input lock")
	check(not basin._response.playing and not game._is_respawning,"residual response/recovery")
	check(player.position.distance_to(player._spawn_position)<0.5,"spawn recovery")
	check(float(game._post_material.get_shader_parameter("red_water"))==0 and float(game._post_material.get_shader_parameter("underwater_depth"))==0,"residual postprocess")

func camera_array() -> Array:
	var t := eye.global_transform
	return [t.basis.x.x,t.basis.x.y,t.basis.x.z,t.basis.y.x,t.basis.y.y,t.basis.y.z,t.basis.z.x,t.basis.z.y,t.basis.z.z,t.origin.x,t.origin.y,t.origin.z]

func set_state(age: float, camera: Array, clock: float) -> void:
	ritual.reset_effects()
	player.position=Vector3(camera[9],camera[10]-ShorePlayer.CAMERA_EYE_HEIGHT,camera[11]); player.rotation=Vector3.ZERO
	eye.global_transform=Transform3D(Basis(Vector3(camera[0],camera[1],camera[2]),Vector3(camera[3],camera[4],camera[5]),Vector3(camera[6],camera[7],camera[8])),Vector3(camera[9],camera[10],camera[11]))
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	if age>=0: ritual._begin(); ritual._physics_process(age)
	ocean._clock=clock; basin.response_age=age
	ShoreRedSeaState.disturbance_clock=clock-age if age>=0 else -1000.0
	player.is_in_red_water=ShoreRedSeaState.contains(player.position) and player.position.y-0.72<ShoreRedSeaState.height(player.position,clock)
	player.underwater_depth=maxf(0,ShoreRedSeaState.height(eye.global_position,clock)-eye.global_position.y) if player.is_in_red_water else 0
	var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	tower.update_abyss_watch(1,eye.global_position); tower._process(0)
	game._process(0); basin._physics_process(0)
	game.get_node("WeatherDirector")._clock=clock; game.get_node("WeatherDirector")._process(0)

func snapshot() -> Dictionary:
	return {"camera":camera_array(),"fov":eye.fov,"near":eye.near,"far":eye.far,"ritual_age":ritual.age,"normalized_progress":ritual.age/ShoreExperience.RITUAL_SECONDS,"rise":ShoreRedSeaState.rise,"agitation":ShoreRedSeaState.agitation,"ocean_clock":ocean._clock,"disturbance_clock":ShoreRedSeaState.disturbance_clock,"underwater_depth":player.underwater_depth,"upflow":player.forced_upflow,"velocity":str(player.velocity),"phase":ritual.phase,"physics_tick":Engine.get_physics_frames(),"response_playback":basin._response.get_playback_position(),"response_pitch":basin._response.pitch_scale,"environment_bus_db":AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Environment"))}

func capture(label: String) -> void:
	for i in 30: await process_frame
	await capture_live(label)

func capture_live(label: String) -> void:
	await RenderingServer.frame_post_draw
	var file := label+".png"
	var img := root.get_texture().get_image()
	check(img.get_size()==Vector2i(480,270) and img.save_png(out+"/"+file)==OK,"capture "+label)
	records.append({"file":file,"state":snapshot(),"sha256":FileAccess.get_sha256(out+"/"+file)})
