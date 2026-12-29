extends SceneTree
var game: Node3D
var out := "res://artifacts/r5a-final/wave-views/"
var records: Array = []
func _initialize() -> void: run.call_deferred()
func shot(label: String, at: Vector3, target: Vector3) -> void:
	game._frame_target(at,target)
	var camera=game.get_node("Player/FirstPersonCamera")
	camera.global_position=at;camera.look_at(target)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+label+"-"+str(root.content_scale_size.y)+"p.png")
	records.append({"view":label,"camera":str(game.get_node("Player/FirstPersonCamera").global_transform),"size":str(root.content_scale_size),"fov":71,"weather_clock":110,"ocean_clock":game.get_node("ShoreWorld/Ocean")._clock})
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready: await process_frame
	var player=game.get_node("Player");player._automated_input=true
	game._qa_daylight=.26;game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110);game._weather._wetness=.65;game._weather._film=.35;game._weather._apply_weather()
	var ocean=game.get_node("ShoreWorld/Ocean")
	ocean._clock=2.0;ocean._physics_process(0);ocean._boat._physics_process(0)
	var eye=ocean.signals.amber.node.get_node("LivingEye")
	var brain=ocean.signals.green.node.get_node("LivingBrain")
	brain._process(0)
	eye.globe.quaternion=Quaternion.IDENTITY
	for organ in [eye,brain]:
		for mat in organ.materials: mat.set_shader_parameter("organ_clock",2.0)
	paused=true;Engine.time_scale=0
	var eye_point:Vector3=ocean._boat.to_global(Vector3(0,1,-1.25))
	# Same stationary boat camera at independently measured wave extrema.
	root.content_scale_size=Vector2i(480,270);DisplayServer.window_set_size(Vector2i(480,270))
	for spec in [["low",25.5833333333],["high",23.2333333333]]:
		ocean._clock=spec[1];ocean._physics_process(0);ocean._boat._physics_process(0)
		await shot("eye-wave-"+spec[0],eye_point+Vector3(4,.5,4),eye_point)
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
	print("FINAL_FIXED_VIEWS_COMPLETE ",out)
	paused=false;Engine.time_scale=1
	await game._quit_cleanly(0)
