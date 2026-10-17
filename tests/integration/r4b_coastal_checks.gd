extends SceneTree
var failures: Array[String]=[]
var observations=[]
func _initialize() -> void: run.call_deferred()
func check(ok: bool,message: String) -> void:
	if not ok: failures.append(message);push_error(message)
func run() -> void:
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	for i in 20: await physics_frame
	var player=game.get_node("Player")
	player._automated_input=true
	player.set_physics_process(false)
	var terrain=game.get_node("ShoreWorld/Terrain")
	var pools=game.get_node("WeatherDirector/RainAccumulation")
	var space=terrain.get_world_3d().direct_space_state
	check(pools.sites.size()==1,"exactly one surveyed retention site")
	check(pools.spill<pools.Site.LEVEL,"outlet below capacity")
	var errors=[]
	for ix in 17:
		for iz in 13:
			var x:=-15.5+ix*0.375;var z:=120.0+iz/3.0
			var height: float=terrain.ground.height(x,z)
			var q:=PhysicsRayQueryParameters3D.create(Vector3(x,0.0,z),Vector3(x,-2,z))
			q.exclude=[player.get_rid()]
			var hit=space.intersect_ray(q)
			if hit.is_empty(): errors.append([x,z,"missing"])
			elif absf(hit.position.y-height)>0.003: errors.append([x,z,hit.position.y,height])
	check(errors.is_empty(),"221 terrain samples agree with real collision within 3 mm")
	observations.append({"terrain_errors":errors,"spill":pools.spill,"initial_level":pools.level})
	# Natural weather at 1x in a numerical integration checks both storage and
	# real overflow reachability. Render/motion proof is a separate run.
	var max_out:=0.0;var previous_level: float=pools.level
	var balance_error:=0.0
	for i in 18000:
		var rain: float=game._weather.weather_profile(float(i)/60.0).rain
		pools.update_rain(1.0/60.0,rain,float(i)/60.0)
		balance_error=maxf(balance_error,absf((pools.level-previous_level)*pools.pool_area-(pools.inflow-pools.overflow-0.000035)/60.0))
		previous_level=pools.level;max_out=maxf(max_out,pools.overflow)
	check(max_out>0.0,"natural storm reaches outlet")
	check(balance_error<0.000001,"storage balance retained below/at capacity")
	var wet_level: float=pools.level
	for i in 600: pools.update_rain(1.0,0.0,float(i))
	check(pools.level<wet_level,"pool recedes without rainfall")
	observations.append({"natural_max_outflow_m3_s":max_out,"balance_error_m3":balance_error,"wet_level":wet_level,"after_dry_600s":pools.level})
	# Cross the modified shelf using production capsule/input in both directions.
	player.position=Vector3(-12.30245,0.0,124.7);player.velocity=Vector3.ZERO
	player.set_physics_process(true);player.reset_physics_interpolation()
	for target in [Vector3(-12.30245,0,120),Vector3(-12.30245,0,124.7)]:
		Input.action_press("move_forward")
		var reached:=false
		for i in 600:
			var d:=Vector2(target.x-player.position.x,target.z-player.position.z)
			if d.length()<0.20: reached=true;break
			player.rotation.y=atan2(-d.x,-d.y)
			await physics_frame
			if game._is_respawning: break
		Input.action_release("move_forward")
		check(reached,"two-way capsule crossing "+str(target))
		check(player.position.y > -1.5,"no fall through shelf")
		observations.append({"target":str(target),"actual":str(player.position),"on_floor":player.is_on_floor()})
	var out:=OS.get_environment("R4B_COASTAL_CHECK_OUT")
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify({"failures":failures,"observations":observations},"  "))
	print("R4B_COASTAL_CHECK_", "PASS" if failures.is_empty() else "FAIL", failures)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
