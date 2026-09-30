extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	if not ok:
		failed=true
		push_error("POLISH_CONTRACTS_FAIL "+why)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	var world := game.get_node("ShoreWorld")
	var weather := game.get_node("WeatherDirector") as ShoreWeatherDirector
	weather.set_process(false)
	var amounts: Array[float]=[]
	for height in [2.0,45.0]:
		player.position.y=height
		weather._clock=0.0
		weather._current_rain=0.5
		weather._current_wind=0.5
		weather._process(2.0)
		amounts.append(weather._current_rain)
	check(amounts[1]-amounts[0]>0.24,"hill rain does not strengthen at the same weather time")
	for i in 3: await physics_frame
	var abyss := world.get_node("Abyss") as ShoreAbyss
	var boat := world.get_node("Ocean/MorrowMotorLaunch") as Node3D
	var samples := {
		"asphalt":Vector3(world.road_center(10),0,10),
		"gravel":Vector3(world.road_center(28)-10,ShoreGeometry.coast_height(-10,28),28),
		"grass":Vector3(world.road_center(111)+50,ShoreGeometry.coast_height(50,111),111),
		"metal":abyss.route_point(0.25),
		"wood":boat.global_position+Vector3.UP*0.6
	}
	for surface in samples:
		var at: Vector3=samples[surface]
		var ray := PhysicsRayQueryParameters3D.create(at+Vector3.UP*2.0,at-Vector3.UP*2.0)
		ray.exclude=[player.get_rid()]
		var hit := player.get_world_3d().direct_space_state.intersect_ray(ray)
		check(not hit.is_empty(),"no contact for "+surface)
		if hit.is_empty(): continue
		player.position=hit.position+Vector3.UP*0.8
		player.is_in_water=false
		var selected: String=player._surface_steps.choose(player)
		check(selected==surface,"contact "+surface+" selected "+selected+" from "+str(hit.collider.get_path()))
	player.is_in_water=true
	check(player._surface_steps.choose(player)=="water","water contact missing")
	for expected in [Vector2i(640,360),Vector2i(480,270)]:
		var key := InputEventKey.new()
		key.keycode=KEY_F8; key.physical_keycode=KEY_F8; key.pressed=true
		Input.parse_input_event(key)
		for i in 3: await process_frame
		check(root.content_scale_size==expected,"F8 expected "+str(expected)+" got "+str(root.content_scale_size))
		key.pressed=false
		Input.parse_input_event(key)
		await process_frame
	print("POLISH_CONTRACTS_","FAIL" if failed else "PASS"," coastal_rain=",amounts[0]," hill_rain=",amounts[1]," surfaces=6 detail=270/360")
	await game._quit_cleanly(2 if failed else 0)
