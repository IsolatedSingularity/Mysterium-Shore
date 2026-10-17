extends SceneTree
var failures: Array[String]=[]
var checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, text: String) -> void:
	checks+=1
	if not ok: failures.append(text);push_error("R4B_FAIL "+text)
func run() -> void:
	var weather_script=load("res://src/systems/weather_director.gd")
	var states: Dictionary={}
	var short_repeat := 0
	for t in range(0,1200,3):
		var state: Dictionary=weather_script.weather_profile(float(t))
		states[state.state]=true
		check(state.rain>=0.06 and state.rain<=1.0,"bounded rain")
		check(state.wind>=0.12 and state.wind<=1.0,"bounded wind")
		check(state==weather_script.weather_profile(float(t)),"reproducible weather")
		if state==weather_script.weather_profile(float(t+18)): short_repeat+=1
	check(states.has("LULL") and states.has("SQUALL") and states.has("BUILDING") and states.has("EASING"),"storm phases")
	check(short_repeat<150,"not a repeating 18 second profile")
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var player=game.get_node("Player")
	var weather=game.get_node("WeatherDirector")
	var world=game.get_node("ShoreWorld")
	check(weather.get_rain_particles().amount==1400,"particle budget preserved")
	check(weather._impacts.multimesh.instance_count==96 and weather._strikes.multimesh.instance_count==96,"impact budgets")
	player.set_physics_process(false)
	var gallery=world.get_node("Abyss/DescentRoute")
	var positions=[Vector3(-20,0.8,28),gallery.route_points[gallery.route_points.size()/2]+Vector3.UP*0.85]
	var exposure=[]
	for at in positions:
		player.position=at
		for i in 70: await physics_frame
		var eye: Vector3=player.get_node("FirstPersonCamera").global_position
		# Independent collision query uses the published physical rain vector,
		# rather than the superseded fixed 0.48 wind/slant approximation.
		var upstream: Vector3=-weather.get_state().rain_velocity.normalized()
		var query := PhysicsRayQueryParameters3D.create(eye,eye+upstream*120.0);query.exclude=[player.get_rid()]
		var hit: Dictionary=world.get_world_3d().direct_space_state.intersect_ray(query)
		check((weather._cover.eye_exposure==1.0)==hit.is_empty(),"cover agrees with actual geometry")
		check(weather._cover.queries_last_tick<=9,"bounded cached cover queries")
		exposure.append(weather.get_state())
	check(exposure[0].rain_exposure>0.95,"open coast exposed")
	check(exposure[1].rain_exposure<0.05,"actual gallery roof sheltered")
	check(game._ambience._weather_state.wind_direction==weather.get_state().wind_direction,"audio consumes same wind state")
	check(world.get_node("LighthouseLandmark").aftermath_motion!=null,"Hydra owner retained")
	check(player.get_node("FirstPersonCamera").fov==69.0,"camera retained")
	var out := OS.get_environment("R4B_SAFETY_OUT")
	if not out.is_empty(): FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify({"checks":checks,"failures":failures,"exposure":exposure,"engine":Engine.get_version_info()},"  "))
	print("R4B_SAFETY_", "PASS" if failures.is_empty() else "FAIL"," checks=",checks)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
