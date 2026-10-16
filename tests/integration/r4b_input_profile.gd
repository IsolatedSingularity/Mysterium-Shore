extends SceneTree
## R4-B baseline: normal controller replay. Section starts are explicit teleports.
## Adapted from the rejected repair's test harness only; no repair runtime imported.
var game: Node
var rows := []
var out := ""
var segment := "startup"
var pass_id := 0
func _initialize() -> void: call_deferred("run")
func action(name: String, down: bool) -> void:
	if down: Input.action_press(name)
	else: Input.action_release(name)
func run() -> void:
	out=OS.get_environment("R4_PROFILE_OUT")
	if out.is_empty(): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	Engine.max_fps=int(OS.get_environment("R4_PROFILE_CAP"))
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var player=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	var info={"engine":Engine.get_version_info(),"executable":OS.get_executable_path(),"cap":Engine.max_fps,"vsync":DisplayServer.window_get_vsync_mode(),"refresh":DisplayServer.screen_get_refresh_rate(),"window_mode":DisplayServer.window_get_mode(),"raster":str(root.content_scale_size),"identity":FileAccess.get_file_as_string("res://build_identity.json") if FileAccess.file_exists("res://build_identity.json") else "source","method":"Input actions and mouse events; teleports only between sections; first/repeated traversals in same process; existing driver cache retained; no encode during performance run"}
	for warm in 20: await process_frame
	player._automated_input=false
	root.grab_focus()
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	if OS.get_environment("R4_PROFILE_DIAG")=="fog-off": game.find_child("CoastalFogVolume",true,false).hide()
	var basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var a: Vector3=basin.approach[2]; var b: Vector3=basin.approach[3]
	var stair: Vector3=a.lerp(b,clampf((-113.8-a.y)/(b.y-a.y),0,1))
	var repeats := 1 if OS.get_environment("R4_PROFILE_SHORT")=="1" else 2
	for repeat in repeats:
		pass_id=repeat
		for section in ["walking","shore-swim","boat","red-entry","forest","hill","rim","gallery"]:
			segment=section
			for key in ["move_forward","move_left","move_right","swim"]: action(key,false)
			player.velocity=Vector3.ZERO
			if section=="walking": player.position=Vector3(game._world.road_center(-31)-0.8,1.08,-31);player.rotation.y=PI
			elif section=="shore-swim": player.position=Vector3(-20,-2.0,28);player.rotation.y=PI/2
			elif section=="boat": player.position=game.get_node("ShoreWorld/Ocean")._boat.global_position+Vector3(0,1.4,0);player.rotation.y=PI/2
			elif section=="red-entry": player.position=stair+Vector3.UP*0.85;player.look_at(b,Vector3.UP);player.rotation.x=0
			elif section in ["forest","hill"]:
				var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
				var index: int=2 if section=="forest" else trail.route.size()-2
				player.position=trail.route[index]+Vector3.UP*0.85
				player.look_at(trail.route[index+1]+Vector3.UP*0.85,Vector3.UP);player.rotation.x=0
			elif section=="rim": player.position=Vector3(game._world.road_center(130),0.85,130);player.rotation.y=PI
			else:
				var route=game.get_node("ShoreWorld/Abyss/DescentRoute").route_points
				var index: int=route.size()/2
				player.position=route[index]+Vector3.UP*0.85
				player.look_at(route[index+3]+Vector3.UP*0.85,Vector3.UP);player.rotation.x=0
			player._camera_pitch=-0.12
			player.reset_physics_interpolation()
			print("R4B_SECTION ",repeat," ",section," position=",player.position)
			var start:=Time.get_ticks_usec(); var previous:=start; var previous_mouse:=start
			action("move_forward",true)
			while Time.get_ticks_usec()-start<5000000:
				await RenderingServer.frame_post_draw
				var now:=Time.get_ticks_usec(); var t:=float(now-start)/1000000.0
				if now-previous_mouse>32000:
					var motion:=InputEventMouseMotion.new();motion.relative=Vector2(sin(t*1.8)*1.4,cos(t*1.2)*0.3);Input.parse_input_event(motion);previous_mouse=now
				if section in ["shore-swim","red-entry"]: action("swim",t>2.6)
				rows.append([repeat,section,t,float(now-previous)/1000.0,Performance.get_monitor(Performance.TIME_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()),RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),player.position.x,player.position.y,player.position.z,player.camera_water_depth,eye.rotation.x,player.rotation.y])
				previous=now
			for key in ["move_forward","swim"]: action(key,false)
			# Flush after each section, outside the measured interval, to retain failures.
			FileAccess.open(out+"/profile.json",FileAccess.WRITE).store_string(JSON.stringify({"info":info,"columns":["pass","section","time","wall_ms","process_ms","physics_ms","render_cpu_ms","render_gpu_ms","draws","x","y","z","camera_depth","pitch","yaw"],"frames":rows}))
	FileAccess.open(out+"/profile.json",FileAccess.WRITE).store_string(JSON.stringify({"info":info,"columns":["pass","section","time","wall_ms","process_ms","physics_ms","render_cpu_ms","render_gpu_ms","draws","x","y","z","camera_depth","pitch","yaw"],"frames":rows}))
	print("R4_INPUT_PROFILE_COMPLETE frames=",rows.size()," cap=",Engine.max_fps)
	await game._quit_cleanly(0)
