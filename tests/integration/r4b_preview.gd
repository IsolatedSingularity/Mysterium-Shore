extends SceneTree
## Fixed native views, deliberately separate from the uncapped performance run.
var game: Node
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var out := OS.get_environment("R4B_PREVIEW_OUT")
	if out.is_empty(): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var player=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	for i in 20: await process_frame
	player.set_physics_process(false)
	game._qa_daylight=0.26
	game._progression.set_process(false)
	game._progression.force_influence_for_qa(0.0)
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var gallery=game.get_node("ShoreWorld/Abyss/DescentRoute")
	var specs=[
		["coast",Vector3(-20,0.4,28),Vector3(-90,4,65)],
		["junction",Vector3(game._world.road_center(22)-1.0,0.85,22),Vector3(-12,-1,32)],
		["forest",trail.route[2]+Vector3.UP*0.85,trail.route[3]+Vector3.UP*2.0],
		["hill",trail.route[-2]+Vector3.UP*0.85,Vector3(-80,25,80)],
		["rim",Vector3(game._world.road_center(139),0.85,139),Vector3(-30,-38,235)],
		["gallery",gallery.route_points[gallery.route_points.size()/2]+Vector3.UP*0.85,gallery.route_points[gallery.route_points.size()/2+3]+Vector3.UP],
		["red-water",Vector3(60,-112.2,245),Vector3(62,-114.6,250)]
	]
	var views=[]
	for spec in specs:
		game._frame_target(spec[1],spec[2])
		player._camera_pitch=eye.rotation.x
		game._weather.set_qa_weather_clock(12.0)
		game._weather.set_process(false)
		game._world.get_node("Ocean").set_process(false)
		game._world.get_node("Ocean")._clock=12.0
		game._weather._apply_weather()
		for i in 30: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+spec[0]+".png")
		views.append({"name":spec[0],"camera":str(eye.global_transform),"fov":eye.fov,"weather":game._weather.get_state(),"weather_clock":12.0,"note":"shader TIME and particle age not fixed; not pixel-deterministic"})
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"views":views,"raster":str(root.content_scale_size),"engine":Engine.get_version_info()},"  "))
	print("R4B_PREVIEW_COMPLETE")
	await game._quit_cleanly(0)
