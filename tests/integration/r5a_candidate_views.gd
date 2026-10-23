extends SceneTree
var game: Node3D
var out:="res://artifacts/r5a-review/candidate/"
var records: Array=[]
func _initialize() -> void:run.call_deferred()
func run() -> void:
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var player=game.get_node("Player");player._automated_input=true
	game._qa_daylight=0.26;game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110.0);game._weather._wetness=0.65;game._weather._film=0.35
	DirAccess.make_dir_recursive_absolute(out)
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var ocean=game.get_node("ShoreWorld/Ocean")
	for i in 4:await physics_frame
	var eye: Vector3=ocean.signals.amber.node.global_position
	var brain: Vector3=ocean.signals.green.node.global_position
	var specs=[
		["entry",trail.route[0]+Vector3.UP*.85,trail.route[2]+Vector3.UP],
		["switchback-matched",Vector3(13.58,3.453634,84),Vector3(19.11672,5.181457,94)],
		["turn-current",trail.shelf+Vector3(-1.7,.85,0),Vector3(23.58,13.01282,84)],
		["structure-side",Vector3(7,3.0,94),trail.shelf],
		["long-support",Vector3(16,5.0,75),Vector3(23.81659,15.0,72)],
		["upper-matched",trail.route[16]+Vector3.UP*.85,trail.route[20]+Vector3.UP],
		["return",trail.shelf+Vector3(-1.7,.85,0),trail.route[4]],
		["eye-context",eye+Vector3(3.5,1.0,4),eye],
		["eye-pickup",eye+Vector3(1.3,.15,1.3),eye],
		["brain-context",brain+Vector3(5,1.6,2),brain+Vector3.UP*.5],
		["brain-pickup",brain+Vector3(1.8,.35,1),brain+Vector3.UP*.5]]
	for size in [Vector2i(480,270),Vector2i(640,360)]:
		root.content_scale_size=size;DisplayServer.window_set_size(size)
		for spec in specs:
			game._frame_target(spec[1],spec[2]);player.set_physics_process(false)
			game._weather.set_qa_weather_clock(110.0);game._weather._apply_weather()
			for i in 12:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out+spec[0]+"-"+str(size.y)+"p.png")
			records.append({"view":spec[0],"size":size,"camera":str(player.get_node("FirstPersonCamera").global_transform),"weather":game._weather.get_state()})
	FileAccess.open(out+"views.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
	print("CANDIDATE_VIEWS_PASS fixed actual scene cameras, not traversal evidence")
	await game._quit_cleanly(0)
