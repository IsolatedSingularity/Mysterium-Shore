extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var terrain=game.get_node("ShoreWorld/Terrain")
	var trail=terrain.get_node("HillMaintenanceSteps")
	var original=preload("res://tests/fixtures/r5a_rejected_hill.gd").new();terrain.add_child(original);original.build(terrain,game._world.road_center)
	assert(original.route==trail.route and original._landing_records==trail._landing_records and original._guard_records==trail._guard_records)
	var a=original.get_node("SmoothFooting").mesh.surface_get_arrays(0)
	var b=trail.get_node("SmoothFooting").mesh.surface_get_arrays(0)
	assert(a[Mesh.ARRAY_VERTEX]==b[Mesh.ARRAY_VERTEX] and a[Mesh.ARRAY_INDEX]==b[Mesh.ARRAY_INDEX],"Walking surface changed")
	game._qa_daylight=.26;game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110.0);game._weather._wetness=.65;game._weather._film=.35;game._weather._apply_weather()
	game.get_node("Player")._automated_input=true
	paused=true;Engine.time_scale=0.0
	var specs=[
		["entry",trail.route[0]+Vector3.UP*.85,trail.route[2]+Vector3.UP],
		["switchback",Vector3(13.58,3.453634,84),Vector3(19.11672,5.181457,94)],
		["side",Vector3(7,3,94),trail.shelf],
		["support-profile",Vector3(17,9,91),Vector3(28,17,93)],
		["upper",trail.route[16]+Vector3.UP*.85,trail.route[20]+Vector3.UP],
		["witness",trail.route[-1]+Vector3.UP*.85,game.get_node("ShoreWorld/Props/ForestWitness").global_position+Vector3.UP*4],
		["return",trail.shelf+Vector3(-1.7,.85,0),trail.route[4]]]
	var out:="res://artifacts/r5a-correction/stairs/";DirAccess.make_dir_recursive_absolute(out)
	var views=[]
	for size in [Vector2i(480,270),Vector2i(640,360)]:
		root.content_scale_size=size;DisplayServer.window_set_size(size)
		for spec in specs:
			game._frame_target(spec[1],spec[2])
			for mode in ["original","revised"]:
				original.visible=mode=="original";trail.visible=mode=="revised"
				for i in 8:await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out+spec[0]+"-"+mode+"-"+str(size.y)+"p.png")
			views.append({"view":spec[0],"size":str(size),"camera":str(game.get_node("Player/FirstPersonCamera").global_transform),"weather":game._weather.get_state(),"fov":71,"clock_frozen":true})
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(views,"  "))
	print("STAIR_COLLISION_EQUIVALENCE_PASS route, landings, guards and actual hidden walking mesh identical")
	print("STAIR_VIEWS_COMPLETE original_bearings=",original.bearings.size()," revised_bearings=",trail.bearings.size())
	paused=false;Engine.time_scale=1.0
	original.queue_free()
	await game._quit_cleanly(0)
