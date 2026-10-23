extends SceneTree
var game: Node3D
var out := "res://artifacts/r5a-final/final-views/"
var records: Array = []
func _initialize() -> void: run.call_deferred()
func shot(label: String, at: Vector3, target: Vector3) -> void:
	game._frame_target(at,target)
	var camera=game.get_node("Player/FirstPersonCamera")
	camera.global_position=at;camera.look_at(target)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+label+"-"+str(root.content_scale_size.y)+"p.png")
	records.append({"view":label,"camera":str(game.get_node("Player/FirstPersonCamera").global_transform),"size":str(root.content_scale_size),"fov":71,"weather_clock":110,"ocean_clock":2.0})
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
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var specs=[
		["spawn",Vector3(game._world.road_center(-28),.85,-28),Vector3(game._world.road_center(15),.85,15)],
		["road-spikes",Vector3(game._world.road_center(60),.85,60),Vector3(game._world.road_center(70),.3,70)],
		["entry",trail.route[0]+Vector3.UP*.85,trail.route[2]+Vector3.UP],
		["switchback",Vector3(13.58,3.453634,84),Vector3(19.11672,5.181457,94)],
		["support-profile",Vector3(17,9,91),Vector3(28,17,93)],
		["witness",trail.route[-1]+Vector3.UP*.85,game.get_node("ShoreWorld/Props/ForestWitness").global_position+Vector3.UP*4],
		["return",trail.shelf+Vector3(-1.7,.85,0),trail.route[4]]]
	# Fixed world cameras are reused before/after even when the organ anchor changes.
	var eye_point:Vector3=ocean._boat.to_global(Vector3(0,1,-1.25))
	var brain_point:Vector3=brain.global_position
	for size in [Vector2i(480,270),Vector2i(640,360)]:
		root.content_scale_size=size;DisplayServer.window_set_size(size)
		for spec in specs: await shot(spec[0],spec[1],spec[2])
		for censored in [false,true]:
			eye.set_censored(censored);brain.set_censored(censored)
			var mode:="censored" if censored else "uncensored"
			await shot("eye-approach-"+mode,eye_point+Vector3(4,.3,4),eye_point)
			await shot("eye-pickup-"+mode,eye_point+Vector3(1.6,-.10,1.6),eye_point)
			await shot("eye-opposite-"+mode,eye_point+Vector3(-2.2,.1,-2.2),eye_point)
			await shot("brain-approach-"+mode,brain_point+Vector3(5,1.1,2),brain_point)
			await shot("brain-pickup-"+mode,brain_point+Vector3(2,.4,1.2),brain_point)
			await shot("brain-contact-"+mode,brain_point+Vector3(-3,.1,1.8),brain_point)
			game._qa_daylight=.12;game._weather._apply_weather()
			await shot("brain-alternate-light-"+mode,brain_point+Vector3(2,.4,1.2),brain_point)
			game._qa_daylight=.26;game._weather._apply_weather()
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
	print("FINAL_FIXED_VIEWS_COMPLETE ",out)
	paused=false;Engine.time_scale=1
	await game._quit_cleanly(0)
