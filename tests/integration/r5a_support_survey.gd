extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var samples=[]
	for b in trail.bearings:
		if b.top-b.ground<5.0:continue
		var row={"x":b.x,"z":b.z,"top":b.top,"ground":b.ground,"uphill":[]}
		for dx in [1,2,3,4,5,6]:row.uphill.append(trail._ground.height(b.x+dx,b.z))
		samples.append(row)
	FileAccess.open("res://artifacts/r5a-correction/support-survey.json",FileAccess.WRITE).store_string(JSON.stringify(samples,"  "))
	print("SUPPORT_SURVEY_COMPLETE tall=",samples.size())
	await game._quit_cleanly(0)
