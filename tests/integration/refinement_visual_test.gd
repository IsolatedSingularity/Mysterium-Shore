extends SceneTree
const OUTPUT_DIR := "res://artifacts/qa/"
var game: Node3D
var player: CharacterBody3D
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	player = game.get_node("Player")
	var world := game.get_node("ShoreWorld")
	var props := world.get_node("Props")
	var ambience := game.get_node("Ambience")
	game._cycle_time = 12.0
	game.get_node("ChasmProgression").set_process(false)
	player.set_physics_process(false)
	props.set_process(false)
	props._hazard_timer = 0.0
	props._process(0.1)
	await _shot("refine-car-lights-on",Vector3(world.road_center(-21.0),1.0,-21),Vector3(world.road_center(-14.0)-2.75,0.7,-14))
	for lens in props._hazard_lenses:
		_check(lens.visible,"indicator lens did not illuminate")
	props._process(0.55)
	await _shot("refine-car-lights-off",player.position,Vector3(world.road_center(-14.0)-2.75,0.7,-14))
	for lens in props._hazard_lenses:
		_check(not lens.visible,"indicator lens did not turn off")
	props.set_process(true)
	await _shot("refine-forest",Vector3(world.road_center(8.0),1.0,8),Vector3(world.road_center(24.0)+15,12,24))
	await _shot("refine-shore",Vector3(-21,-1.4,28),Vector3(-37,-3.8,45))
	await _shot("refine-moon",Vector3(-21,-1.4,28),Vector3(-9000,1400,-3500))
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	await _shot("refine-shaft-entry",Vector3(0,0.85,145.7),Vector3(28,-8,160))
	var abyss := world.get_node("Abyss") as ShoreAbyss
	await _shot("refine-shaft-descent",abyss.route_point(0.35)+Vector3.UP*0.85,abyss.route_point(0.39)+Vector3.UP)
	await _shot("refine-shaft-depth",abyss.route_point(0.75)+Vector3.UP*0.85,Vector3(0,-160,196))
	await _shot("refine-shaft-up",abyss.route_point(1.0)+Vector3.UP*0.85,Vector3(0,0,196))
	# The alarm must trigger once on entry, stop, and require leaving before rearming.
	player.position = Vector3(6.5,0.85,55)
	for i in 60: await process_frame
	_check(ambience.get_audio_telemetry().alarm_count==1,"car alarm did not trigger on approach")
	for i in 600: await process_frame
	_check(ambience.get_audio_telemetry().alarm_count==1 and not ambience.get_audio_telemetry().alarm_playing,"car alarm retriggered while standing nearby")
	player.position = Vector3(0,0.85,20)
	for i in 10: await process_frame
	player.position = Vector3(6.5,0.85,55)
	for i in 10: await process_frame
	_check(ambience.get_audio_telemetry().alarm_count==2,"car alarm did not rearm after leaving")
	print("REFINEMENT_VISUAL_%s indicators=on-and-off alarm=entry-stop-rearm" % ["FAIL" if failed else "PASS"])
	await game._quit_cleanly(2 if failed else 0)

func _shot(label: String,position: Vector3,target: Vector3) -> void:
	game._frame_target(position,target)
	for i in 30: await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	_check(root.get_texture().get_image().save_png(OUTPUT_DIR.path_join(label+".png"))==OK,"capture save failed")

func _check(condition: bool,message: String) -> void:
	if not condition:
		failed = true
		push_error("REFINEMENT_VISUAL_FAIL "+message)
