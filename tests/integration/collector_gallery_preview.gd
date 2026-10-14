extends SceneTree
var game: Node3D
var player: CharacterBody3D
var eye: Camera3D
var abyss: ShoreAbyss
var out: String
var records := []
func _initialize() -> void: run.call_deferred()
func run() -> void:
	out=OS.get_environment("COLLECTOR_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30: await physics_frame
	if "--motion" in OS.get_cmdline_user_args():
		await motion()
	else:
		player.set_physics_process(false)
		game.get_node("ChasmProgression").set_process(false)
		game.get_node("ChasmProgression").force_influence_for_qa(1.0)
		var target := ShoreAbyss.CENTER+Vector3(sin(3.2)*98,-71,-cos(3.2)*98)
		await shot("01-shaft-rim",abyss.route_point(0.015),target)
		await shot("02-r3-landing",outer_lane(0.370),target)
		await shot("03-lower-stair",abyss.route_point(0.77),target+Vector3.UP*5)
		await shot("04-cross-shaft",abyss.route_point(0.585),target)
		await shot("02-r3-landing-repeat",outer_lane(0.370),target)
	var f := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"source":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"seed":711,"viewport":str(root.get_visible_rect().size),"frames":records,"clock_policy":"Still TIME frozen, ocean/weather clocks 48 s; motion production physics fixed 60 fps, staged start. No visual acceptance."},"  "))
	await game._quit_cleanly(0)
func shot(label: String, at: Vector3, target: Vector3) -> void:
	Engine.time_scale=0
	player.position=at+Vector3.UP*0.85; player.rotation=Vector3.ZERO
	eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
	eye.look_at(target,Vector3.UP)
	game.get_node("ShoreWorld/Ocean")._clock=48
	game.get_node("ShoreWorld/Ocean")._physics_process(0)
	game.get_node("WeatherDirector").set_qa_weather_clock(48)
	game.get_node("WeatherDirector")._process(0); game._process(0)
	for i in 12: await process_frame
	await save(label)
func save(label: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/"+label+".png")
	records.append({"file":label+".png","eye":str(eye.global_transform),"origin":[eye.global_position.x,eye.global_position.y,eye.global_position.z],"fov":eye.fov,"near":eye.near,"far":eye.far,"position":str(player.position),"floor":player.is_on_floor(),"physics_tick":Engine.get_physics_frames(),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)})
func motion() -> void:
	player.position=abyss.route_point(0.34375)+Vector3.UP*0.85; player.velocity=Vector3.ZERO
	for i in 30: await physics_frame
	var index := 222
	var start_position := player.position
	Input.action_press("move_forward")
	for i in 900:
		var target: Vector3=abyss._route.route_points[index]
		var delta := target-player.position
		if Vector2(delta.x,delta.z).length()<0.65: index=mini(index+1,259)
		player.rotation.y=atan2(-delta.x,-delta.z)
		player._camera_pitch=deg_to_rad(-22.0)
		await physics_frame
		if i%4==0: await save("walk-%04d"%(i/4))
	Input.action_release("move_forward")
	print("COLLECTOR_WALK displacement=",player.position.distance_to(start_position)," end_route_index=",index," floor=",player.is_on_floor())

func outer_lane(t: float) -> Vector3:
	var p := abyss.route_point(t)
	return p+Vector3(sin(t*TAU*1.35),0,-cos(t*TAU*1.35))*1.65
