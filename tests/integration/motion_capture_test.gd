extends SceneTree
## Isolated temporal renderer probes. Route reachability is checked separately.
var game: Node3D
const OUT := "res://artifacts/qa/refinement/motion/"
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("MOTION_CAPTURE_FAIL requires graphical rendering"); quit(2); return
	DirAccess.make_dir_recursive_absolute(OUT)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	await clip("passenger",Vector3(-72,-1.8,51),Vector3(-74,-2.2,54))
	await clip("ocean",Vector3(-25,-2.4,28),Vector3(-150,-3.3,-22))
	ShoreRedSeaState.rise=24.0; ShoreRedSeaState.agitation=1.0
	await clip("red-flood",Vector3(6,-87,188),Vector3(6,-90,206))
	ShoreRedSeaState.rise=0.0; ShoreRedSeaState.agitation=0.0
	var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	tower.update_abyss_watch(1.0,Vector3(0,1,139))
	await clip("crown",Vector3(0,1,139),tower.get_landmark_target(),true)
	print("MOTION_CAPTURE_PASS four clips, 120 rendered frames each at 30 fps")
	await game._quit_cleanly(0)
func clip(label: String,at: Vector3,target: Vector3,moving := false) -> void:
	game._frame_target(at,target)
	for i in 30: await process_frame
	for frame in 120:
		if moving:
			game._frame_target(at+Vector3(sin(frame*0.035)*1.5,0,0),target+Vector3.UP*sin(frame*0.04)*2.0)
		for tick in 2: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT+label+"-%03d.png"%frame)
