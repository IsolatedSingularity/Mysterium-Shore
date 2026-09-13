extends SceneTree
var game: Node3D
var failed := false
const OUT := "res://artifacts/qa/"
func _initialize() -> void: call_deferred("_run")
func shot(label: String,at: Vector3,target: Vector3) -> void:
	game._frame_target(at,target)
	for i in 35: await process_frame
	await RenderingServer.frame_post_draw
	if root.get_texture().get_image().save_png(OUT.path_join("horror-"+label+".png"))!=OK: failed=true
func _run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game._qa_daylight=0.14
	var player := game.get_node("Player") as ShorePlayer
	var world := game.get_node("ShoreWorld")
	var progression := game.get_node("ChasmProgression")
	progression.set_process(false)
	progression.force_influence_for_qa(0.0)
	for i in 20: await physics_frame
	await shot("fog-road",Vector3(0,0.84,8),Vector3(0,0.8,42))
	await shot("road-rear",Vector3(0,0.84,-68),Vector3(0,0,-110))
	await shot("anchor",Vector3(-26.7,-3.1,26.6),Vector3(-26,-3.35,28))
	await shot("lens",Vector3(-46.7,-2.3,38.6),Vector3(-47.3,-3.0,39.3))
	for car_name in ["BreakdownSedan","AbandonedWagon"]:
		var car := world.get_node("Props/"+car_name) as Node3D
		for side in [-1.0,1.0]:
			await shot(car_name+str(side),car.to_global(Vector3(2.4,1.5,side*4.7)),car.to_global(Vector3(0,0.9,side*2.5)))
	var tower := world.get_node("LighthouseLandmark") as ShoreLighthouse
	for influence in [0.0,0.78,1.0]:
		progression.force_influence_for_qa(influence)
		await shot("tower-"+str(influence),Vector3(0,0.84,139),tower._curve_point(0.65))
	var abyss := world.get_node("Abyss") as ShoreAbyss
	for t in [0.02,0.25,0.51,0.91]:
		await shot("stairs-"+str(t),abyss.route_point(t)+Vector3.UP*1.42,abyss.route_point(t+0.025)+Vector3.UP*0.5)
	var basin := abyss.find_child("RedWater",true,false) as Node3D
	await shot("red-basin",abyss.route_point(1.0)+Vector3.UP*1.42,basin.global_position)
	await shot("red-water",basin.global_position+Vector3(7,6,8),basin.global_position)
	await shot("shaft-scale",abyss.route_point(0.8)+Vector3.UP*1.42,Vector3(0,-60,196))
	print("HORROR_VISUAL_", "FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)
