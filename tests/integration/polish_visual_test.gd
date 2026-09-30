extends SceneTree
var game: Node3D
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("POLISH_VISUAL_FAIL requires a graphical renderer")
		quit(2)
		return
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	var world=game.get_node("ShoreWorld")
	var figure=world.get_node("Props/ForestWitness")
	var eye_at=figure.position+Vector3(-12,0,-12)
	eye_at.y=ShoreGeometry.coast_height(eye_at.x-world.road_center(eye_at.z),eye_at.z)+0.85
	for raster in [270,360]:
		root.content_scale_size=Vector2i(480,270) if raster==270 else Vector2i(640,360)
		await shot("hill-"+str(raster),eye_at,figure.position+Vector3.UP*7)
		await shot("boat-"+str(raster),Vector3(-70,-2.7,49),Vector3(-74,-2.2,54))
		await shot("foam-"+str(raster),Vector3(-19,-1,28),Vector3(-30,-3.8,31))
		await shot("moon-"+str(raster),Vector3(-25,-2.4,28),Vector3(-900,70,-350))
		await shot("wreck-"+str(raster),Vector3(-20,-1,5),Vector3(-310,2,-125))
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	await shot("crown",Vector3(0,.85,139),world.get_lighthouse_target())
	var abyss=world.get_node("Abyss")
	await shot("embedded",abyss.route_point(1.0)+Vector3.UP,world.get_node("Ocean").signals.red.node.global_position+Vector3.UP*5)
	world.get_node("LighthouseLandmark").finale_pressure=1.0
	var deep: Vector3=abyss.route_point(1.0)+Vector3.UP
	world.get_node("LighthouseLandmark").update_abyss_watch(1.0,deep)
	await shot("finale-look-up",deep,world.get_lighthouse_target())
	await shot("finale-center",Vector3(0,-101,196),world.get_lighthouse_target())
	world.get_node("LighthouseLandmark").finale_pressure=0.0
	for i in 6:
		var at: Vector3 = eye_at+Vector3(float(i)*0.65,0,0)
		at.y=ShoreGeometry.coast_height(at.x-world.road_center(at.z),at.z)+0.85
		await shot("hill-motion-%02d"%i,at,figure.position+Vector3.UP*7)
	await game._quit_cleanly(0)
func shot(label: String,at: Vector3,target: Vector3) -> void:
	game._frame_target(at,target)
	for i in 24: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://artifacts/qa/polish/"+label+".png")
	print("CAPTURE ",label)



