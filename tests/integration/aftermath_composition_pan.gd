extends "res://tests/integration/destruction_preview.gd"
## Diagnostic respawn panorama, same production aftermath and real audio clock.
func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	RenderingServer.frame_pre_draw.connect(record_render)
	for i in 30: await physics_frame
	game._debug_respawn()
	var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	tower.persistent_red=true
	start_audio(); active=true; stage="aftermath-pointwise"
	player.rotation.y=PI-1.38; player._camera_pitch=deg_to_rad(30)
	await advance(17*60)
	stage="aftermath-pan-360"
	for i in 420:
		player.rotation.y=PI-1.38+TAU*float(i)/419.0
		player._camera_pitch=deg_to_rad(30)
		await advance(6)
	await finish()
