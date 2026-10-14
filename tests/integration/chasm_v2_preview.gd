extends "res://tests/integration/r3_gallery_preview.gd"
## Fixed before implementation. All targets are world coordinates, not new masses.
func run() -> void:
	out=OS.get_environment("SHORE_R3_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30: await physics_frame
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	await shot("01-rim",abyss.route_point(0.0),Vector3(30,-22,210))
	await shot("02-upper",abyss.route_point(0.16),Vector3(42,-35,235))
	await shot("03-middle",abyss.route_point(0.365),Vector3(85,-48,211))
	await shot("04-lower",abyss.route_point(0.82),Vector3(32,-100,236))
	await shot("05-upward",abyss.route_point(0.57),Vector3(40,-28,230))
	await shot("06-basin",abyss.route_point(0.995),game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin").approach[3])
	await shot("03-middle-repeat",abyss.route_point(0.365),Vector3(85,-48,211))
	var f := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"source":OS.get_environment("SHORE_CAPTURE_COMMIT"),"frames":records,"seed":711,"clock":48,"viewport":str(root.get_visible_rect().size),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"policy":"Identical fixed pre-implementation cameras, production 69-degree FOV, fixed weather/ocean clocks and time_scale=0. Staged inspection, not traversal certification.","human_approved":false},"  "))
	await game._quit_cleanly(0)
