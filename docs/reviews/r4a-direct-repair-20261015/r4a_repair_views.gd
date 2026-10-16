extends SceneTree
var game: Node3D
var out: String
var frames := []
func _initialize() -> void: call_deferred("run")
func run() -> void:
	out=OS.get_environment("SHORE_R4_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	var player: ShorePlayer=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	for i in 30: await process_frame
	game.process_mode=Node.PROCESS_MODE_DISABLED
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	var ocean: ShoreOcean=game.get_node("ShoreWorld/Ocean")
	ocean._clock=12.0; ocean._physics_process(0)
	var weather=game.get_node("WeatherDirector")
	weather._clock=12.0; weather._process(0)
	var views := [
		["shore",Vector3(-13,0.0,28),Vector3(-34,-3.8,35)],
		["ocean-high",Vector3(-14,14,28),Vector3(-90,-3.7,60)],
		["ocean-shallow",Vector3(-25,-1.0,28),Vector3(-30,-4.2,31)],
		["boat",Vector3(-65,-2.2,35),Vector3(-140,-3.7,70)],
		["ocean-under",Vector3(-42,-5.1,28),Vector3(-48,-2,35)],
		["red-rim",Vector3(25,-1,155),Vector3(0,-114.5,196)],
		["red-shallow",Vector3(12,-110,188),Vector3(6,-116,199)],
		["red-deep",Vector3(0,-103,181),Vector3(0,-115,207)],
		["red-under",Vector3(8,-117,188),Vector3(6,-111,199)]]
	var basin: Node3D=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var a: Vector3=basin.approach[2]
	var b: Vector3=basin.approach[3]
	var target := a.lerp(b,clampf((-115.0-a.y)/(b.y-a.y),0,1))
	views.append(["red-stair-contact",target+Vector3(-4,5,-4),target])
	views.append(["shore-contact",Vector3(-21,-1.3,38),Vector3(-31,-3.7,40)])
	views.append(["red-floating",target+Vector3(-2,0.65,-2),target+Vector3(1,-1.0,1)])
	views.append(["ocean-cross-above",Vector3(-42,-3.60,28),Vector3(-52,-3.8,38)])
	views.append(["ocean-cross-below",Vector3(-42,-3.90,28),Vector3(-52,-3.8,38)])
	print("R4_STAIRS ",basin.approach)
	for v in views:
		player.global_position=v[1]-Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		eye.global_position=v[1]; eye.look_at(v[2]); eye.fov=69
		game._sync_camera_presentation()
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		img.save_png(out+"/"+v[0]+".png")
		frames.append({"view":v[0],"eye":str(v[1]),"target":str(v[2]),"size":str(img.get_size()),"clock":12.0,"fov":69})
	var f:=FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames":frames,"kind":"staged fixed poses; not route or crossing proof","source":OS.get_environment("SHORE_CAPTURE_COMMIT")},"  ")); f.close()
	await game._quit_cleanly(0)
