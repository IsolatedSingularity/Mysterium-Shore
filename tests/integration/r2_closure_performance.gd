extends SceneTree
## Staged benchmark only. Ordinary route proof lives in ritual_journey_test.gd.
var samples: Array = []
func _initialize() -> void: call_deferred("run")
func stats(values: Array) -> Dictionary:
	var sorted := values.duplicate(); sorted.sort()
	var total := 0.0
	for value in sorted: total+=value
	return {"frames":sorted.size(),"mean_ms":total/sorted.size(),"p95_ms":sorted[int(ceil(sorted.size()*0.95))-1],"max_ms":sorted[-1]}
func run() -> void:
	var out := OS.get_environment("SHORE_R2_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	Engine.max_fps=0
	seed(711)
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	var player := game.get_node("Player") as ShorePlayer
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	var ritual := game.get_node("ShoreRitual")
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	var binding: Node3D=ocean.signals.red.interaction
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var outward: Vector3=basin.approach[2]-binding.global_position; outward.y=0; outward=outward.normalized()
	player.position=binding.global_position+outward*1.65-Vector3.UP*1.0
	player.velocity=Vector3.ZERO
	var silence := AudioEffectAmplify.new(); silence.volume_db=-80
	AudioServer.add_bus_effect(0,silence)
	for i in 240: await RenderingServer.frame_post_draw
	var toward := binding.global_position-eye.global_position
	player.rotation.y=atan2(-toward.x,-toward.z); player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
	for i in 4: await physics_frame
	Input.action_press("interact"); await physics_frame; await physics_frame; Input.action_release("interact")
	if ritual.age<0: push_error("PERF_R2 interaction failed"); await game._quit_cleanly(2); return
	toward=Vector3(0,20,196)-eye.global_position
	player.rotation.y=atan2(-toward.x,-toward.z); player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
	var last := Time.get_ticks_usec()
	while ritual.recovery_count==0:
		await RenderingServer.frame_post_draw
		var now := Time.get_ticks_usec()
		samples.append({"age":ritual.age,"ms":float(now-last)/1000.0})
		last=now
	var all := stats(samples.map(func(s): return s.ms))
	var windows := {}
	for window in [["onset",0.0,4.0],["rise",4.0,12.0],["contact-fracture",12.0,18.6]]:
		windows[window[0]]=stats(samples.filter(func(s): return s.age>=window[1] and s.age<window[2]).map(func(s): return s.ms))
	var passed: bool=all.p95_ms<=1000.0/60.0
	for value in windows.values(): passed=passed and value.p95_ms<=1000.0/60.0
	var f := FileAccess.open(out+"/result.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":passed,"all":all,"windows":windows,"samples":samples,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"internal":str(root.get_visible_rect().size),"window":str(DisplayServer.window_get_size()),"camera":str(eye.global_transform),"fov":eye.fov,"max_fps":Engine.max_fps,"physics_ticks":Engine.physics_ticks_per_second,"audio_driver":AudioServer.get_driver_name(),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"policy":"240 rendered warmup frames; no fixed FPS, no screenshots/readback during timed run; actual E and live ritual from staged binding position; 60 fps minimum per window, 144 stretch reported separately"},"  ")); f.close()
	print("R2_CLIMAX_PERF_","PASS" if passed else "FAIL"," all=",all," windows=",windows)
	await game._quit_cleanly(0 if passed else 2)
