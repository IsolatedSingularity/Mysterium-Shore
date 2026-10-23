extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	for z in [92,94,96,98,100,102,104,106]:
		var row=[]
		for x in [13.58,15.7,17.4,19.12,20.82,22.5,23.58]:
			row.append(snappedf(trail._ground.height(x,z),0.01))
		print("SITE_SECTION z=",z," heights=",row)
	await game._quit_cleanly(0)
