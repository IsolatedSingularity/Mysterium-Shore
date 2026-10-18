extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var player=game.get_node("Player")
	player._automated_input=true
	game._qa_daylight=0.26
	game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110.0)
	game._weather._wetness=0.65;game._weather._film=0.35
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var shelf=Vector3(19.11672,4.481457,94)
	var out="res://artifacts/qa/production-views/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	var specs=[
		["switchback",Vector3(13.58,3.453634,84),shelf+Vector3(0,0.7,0)],
		["turn",shelf+Vector3(-1.7,0.85,0),Vector3(23.58,13.01282,84)],
		["upper",trail.route[16]+Vector3.UP*0.85,trail.route[20]+Vector3.UP],
		["coast",Vector3(game._world.road_center(-28),0.85,-28),Vector3(-78,4,-60)],
		["buoy",Vector3(-25,-0.6,-48),Vector3(-78,3,-60)],
		["boat",Vector3(-22,-0.6,35),Vector3(-74,-1.8,54)]]
	var views=[]
	for spec in specs:
		game._frame_target(spec[1],spec[2]);player.set_physics_process(false)
		game._weather.set_qa_weather_clock(110.0);game._weather._apply_weather()
		for i in 16:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+spec[0]+".png")
		views.append({"name":spec[0],"camera":str(player.get_node("FirstPersonCamera").global_transform),"fov":player.get_node("FirstPersonCamera").fov,"weather":game._weather.get_state()})
	var buoy=game.get_node("ShoreWorld/Props/MaritimeBuoy")
	var boat=game.get_node("ShoreWorld/Ocean/MorrowMotorLaunch")
	var record={"views":views,"route":str(trail.route),"shelf":str(trail.shelf),"buoy_position":str(buoy.position),"buoy_scale":str(buoy.scale),"boat_position":str(boat.position),"separation_xz":Vector2(buoy.position.x-boat.position.x,buoy.position.z-boat.position.z).length(),"fog_density":game._weather._fog_material.get_shader_parameter("density"),"engine":Engine.get_version_info()}
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(record,"  "))
	print("PRODUCTION_VIEWS_PASS ",out)
	await game._quit_cleanly(0)
