extends SceneTree
## Real-world wind, water-contact and lens-direction regression observations.
var failures: Array[String]=[]
func _initialize() -> void: run.call_deferred()
func check(ok: bool,message: String) -> void:
	if not ok: failures.append(message);push_error(message)
func run() -> void:
	var out:=OS.get_environment("R4B_RESPONSE_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var w=game._weather
	var p=game.get_node("Player")
	var ocean=game._world.get_node("Ocean")
	p.set_physics_process(false);w.set_process(false)
	w._current_direction=Vector2(-1,0);w._current_rain=0.9
	w._current_wind=0.2;w._gust=0.0;w._apply_weather()
	var lull: Vector3=w._rain_velocity
	w._current_wind=0.95;w._gust=0.9;w._apply_weather()
	var gust: Vector3=w._rain_velocity
	check(absf(gust.x)>absf(lull.x)*3.0,"gust changes horizontal rain transport, not only opacity")
	check(is_equal_approx(gust.y,lull.y),"wind preserves vertical terminal-speed target")
	check(absf(w._rain_process_material.gravity.x)>1.0,"gust accelerates existing airborne particles")
	game._frame_target(Vector3(-20,0.4,28),Vector3(-28,-3.72,29))
	p._camera_pitch=p.get_node("FirstPersonCamera").rotation.x
	for i in 90: await physics_frame
	var ocean_contacts:=0
	var moving_height:=0.0
	for i in 90:
		await physics_frame
		for k in 96:
			var data: Color=w._impacts.multimesh.get_instance_custom_data(k)
			var age: float=w._impact_clock-data.r-data.g
			if data.g<=0 or data.a<1.5 or age<0 or age>0.48: continue
			ocean_contacts+=1
			var at: Vector3=w._impacts.multimesh.get_instance_transform(k).origin
			moving_height=maxf(moving_height,absf(at.y-0.018-ocean.surface_height(at)))
		for material in w._rain_surfaces:
			check(is_equal_approx(material.get_shader_parameter("rain_sea_clock"),ocean._clock),"rain reads current production sea clock")
			check(material.get_shader_parameter("rain_waves")==PackedVector4Array(ShoreSeaState.WAVES),"rain reads unchanged production waves")
	check(ocean_contacts>0,"near-water view receives real ocean-classified impacts")
	check(moving_height>0.005,"test exercises moving water beyond a frozen contact plane")
	check(w._cover.rain_direction.is_equal_approx(gust.normalized()),"shelter uses the same gust-driven incoming ray")
	var lens=game.get_node("LensRain")
	check(absf(lens.material.get_shader_parameter("drop_slant"))>0.01,"screen beads respond to camera-relative crosswind")
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/near-water.png")
	FileAccess.open(out+"/checks.json",FileAccess.WRITE).store_string(JSON.stringify({"failures":failures,"lull_velocity":str(lull),"gust_velocity":str(gust),"ocean_contact_samples":ocean_contacts,"max_frozen_contact_error_m":moving_height,"limits":"Diagnostic fixed weather; production wave clock runs. Shader uniform/contact evidence is not artistic acceptance or ocean-mesh interpolation certification."},"  "))
	print("R4B_RAIN_RESPONSE_","PASS" if failures.is_empty() else "FAIL",failures)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
