extends SceneTree
var game: Node3D
var player: ShorePlayer
var failed := false
func _initialize() -> void: call_deferred("run")
func run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	player=game.get_node("Player")
	game.get_node("HUDLayer/ControlHint").hide()
	game._cycle_time=15.0
	game.get_node("ChasmProgression").set_process(false)
	var world := game.get_node("ShoreWorld")
	var abyss := world.get_node("Abyss") as ShoreAbyss
	var basin := abyss.get_node("DescentRoute/RedTidalBasin")
	await shot("shore-foam",Vector3(-19,-1.0,28),Vector3(-30,-3.8,31))
	await shot("ocean-swell",Vector3(-37,-3.4,30),Vector3(-52,-3.5,43))
	await shot("ocean-dive",Vector3(-40,-6.2,30),Vector3(-49,-5.1,42),2.0)
	await shot("buoy",Vector3(-58,-3.3,-15),Vector3(-62,0,-20))
	var figure := world.get_node("Props/ForestWitness") as Node3D
	await shot("forest-witness",Vector3(world.road_center(98.0)+4.5,ShoreGeometry.coast_height(4.5,98.0)+1.0,98.0),figure.position+Vector3.UP*12.5)
	await shot("shaft-wall",abyss.route_point(0.38)+Vector3.UP,abyss.excavated_point(0.38*TAU*1.35,42))
	await shot("stairs-joints",abyss.route_point(0.32)+Vector3.UP,abyss.route_point(0.345))
	await shot("red-depth",abyss.route_point(0.82)+Vector3.UP,Vector3(0,-114,196))
	await shot("red-surface",Vector3(10,-114.5,196),Vector3(0,-114.5,240))
	await create_timer(1.2).timeout
	await shot("red-surface-later",player.position,Vector3(0,-114.5,240))
	var relic: Node3D=world.get_node("Ocean").signals.red.node
	await shot("red-relic",relic.global_position+Vector3(0,-0.4,-2.3),relic.global_position,2.5)
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	await shot("lighthouse-watch",Vector3(0,0.85,139),world.get_lighthouse_target())
	await shot("lighthouse-from-depth",abyss.route_point(1.0)+Vector3.UP,world.get_lighthouse_target())
	basin.awaken()
	await shot("relic-response",Vector3(10,-114.5,196),Vector3(0,-114.5,240))
	print("SECOND_VISUAL_CAPTURE_", "FAIL" if failed else "PASS", " count=14 renderer=",RenderingServer.get_video_adapter_name())
	await game._quit_cleanly(2 if failed else 0)
func shot(label: String,at: Vector3,target: Vector3,depth := 0.0) -> void:
	if label.begins_with("red-surface") or label=="relic-response":
		at.y=ShoreRedSeaState.height(at,game.get_node("ShoreWorld/Ocean")._clock)-0.1
	game._frame_target(at,target)
	player.underwater_depth=depth
	player.is_in_red_water=at.y<-100.0
	for i in 40: await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png("res://artifacts/qa/second-"+label+".png")
	if error!=OK:
		failed=true
		push_error("capture failed "+label)
