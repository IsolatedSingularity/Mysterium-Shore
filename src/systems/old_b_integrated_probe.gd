extends RefCounted
## Explicit packaged/source parity evidence, never run during ordinary gameplay.
static func start(game: Node3D) -> void:
	var out := OS.get_environment("OLD_B_PACKAGE_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):
		push_error("Package probe needs a fresh OLD_B_PACKAGE_OUT directory")
		await game._quit_cleanly(2)
		return
	DirAccess.make_dir_recursive_absolute(out)
	var tree := game.get_tree()
	var player: CharacterBody3D = game.get_node("Player")
	var eye: Camera3D = player.get_node("FirstPersonCamera")
	var abyss: Node3D = game.get_node("ShoreWorld/Abyss")
	game._qa_daylight=0.12
	for i in 30: await tree.physics_frame
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	var records := []
	for view in ["approach-0.810", "forward-0.810", "return-0.940"]:
		Engine.time_scale=0
		var t := 0.94 if view.begins_with("return") else 0.81
		var at: Vector3 = abyss.route_point(t)
		var direction: Vector3 = abyss.route_point(t+0.002)-at
		direction.y=0;direction=direction.normalized()
		var target: Vector3 = at+Vector3.UP*1.49+direction*30+Vector3.DOWN*5.29
		if view.begins_with("return"):target=at+Vector3.UP*1.49-direction*30+Vector3.UP*5.29
		if view.begins_with("approach"):target=ShoreAbyss.CENTER+Vector3(sin(1.1)*86,-72,-cos(1.1)*86)
		player.position=at+Vector3.UP*0.85;player.rotation=Vector3.ZERO
		eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT;eye.look_at(target,Vector3.UP)
		game.get_node("ShoreWorld/Ocean")._clock=48
		game.get_node("ShoreWorld/Ocean")._physics_process(0)
		game.get_node("WeatherDirector").set_qa_weather_clock(48)
		game.get_node("WeatherDirector")._process(0);game._process(0)
		for i in 12: await tree.process_frame
		await RenderingServer.frame_post_draw
		var screenshot := game.get_viewport().get_texture().get_image()
		screenshot.save_png(out+"/"+view+".png")
		records.append({"file":view+".png","eye":str(eye.global_transform),"position":str(player.position),"fov":eye.fov,"near":eye.near,"far":eye.far,"physics_tick":Engine.get_physics_frames(),"size":[screenshot.get_width(),screenshot.get_height()]})
	var assembly: Node3D = abyss.get_node("OldBIntegrated")
	var collisions := assembly.find_children("PrototypeCollision", "StaticBody3D", true, false).size()
	var ok: bool = collisions==17 and not abyss.get_node("CollectorGallery").visible
	var identity := FileAccess.get_file_as_string("res://build_identity.json") if FileAccess.file_exists("res://build_identity.json") else "source checkout"
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"pass":ok,"frames":records,"identity":identity,"collision_meshes":collisions,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"executable":OS.get_executable_path(),"status":"REVIEW / UNACCEPTED / HOLD","clock_policy":"Fresh matching source and EXE probe, fixed60, same order; staged camera, ocean/weather48. Not a pixel-determinism claim or ordinary walk."},"  "))
	print("EXE_OLD_B_INTEGRATED_", "PASS" if ok else "FAIL", " collision_meshes=",collisions)
	await game._quit_cleanly(0 if ok else 2)
