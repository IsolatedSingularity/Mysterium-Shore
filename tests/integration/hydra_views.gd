extends SceneTree
## Fixed gameplay cameras. No actor-dependent framing or lens/scale changes.
func _initialize() -> void: call_deferred("run")
func vec(v: Vector3) -> Array: return [v.x,v.y,v.z]
func run() -> void:
	var out := OS.get_environment("SHORE_HYDRA_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	AudioServer.set_bus_mute(0,true)
	for i in 30: await physics_frame
	game._debug_respawn()
	var player: ShorePlayer=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var tower: ShoreLighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	var baseline=load("res://artifacts/qa/hydra/history/baseline_lighthouse.gd").new()
	game.add_child(baseline); baseline.build(); baseline.set_process(false); baseline._aftermath.hide()
	game.process_mode=Node.PROCESS_MODE_DISABLED; Engine.time_scale=0
	var records := []
	var views := [["road-fork",Vector3(game._world.road_center(75),0.85,75),PI-2.2,70.0],
		["coast-fork",Vector3(-20,1,28),1.35,68.0],
		["rim-fork",Vector3(game._world.road_center(139),0.85,139),PI-2.2,70.0],
		["preserved-principal",Vector3(game._world.road_center(-31)-0.8,0.85,-31),PI-0.985,30.0]]
	for view in views:
		player.position=view[1]; player.rotation.y=view[2]; player._camera_pitch=deg_to_rad(view[3])
		player._update_head_bob(0,0,0); eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		game._process(0)
		for variant in ["old-pre","new-pre","old-aftermath","before-threshold","opening","middle","complete","spasm"]:
			tower.visible=not variant.begins_with("old-"); baseline.visible=not tower.visible
			var selected=tower if tower.visible else baseline
			selected.persistent_red=not variant.ends_with("pre"); selected.finale_pressure=0
			if tower.visible:
				tower.aftermath_motion=preload("res://src/world/lighthouse_aftermath.gd").new()
				tower._aftermath_eye_valid=false; tower.hydra._has_target=false
			else: baseline.aftermath_motion=load("res://artifacts/qa/hydra/history/baseline_motion.gd").new()
			if not variant.ends_with("pre"):
				selected.aftermath_motion.begin(711,true)
				for i in 100: selected.aftermath_motion.advance(0.1)
				if variant in ["opening","middle","complete","spasm"]:
					tower.aftermath_motion.begin_growth(tower.hydra_growth_seconds)
					var seconds: float={"opening":3.5,"middle":13.0,"complete":28.0,"spasm":32.0}[variant]
					for i in int(seconds*10): tower.aftermath_motion.advance(0.1)
			selected.update_abyss_watch(0,eye.global_position)
			selected._aftermath.revealed=selected.persistent_red; selected._aftermath.age=20
			selected._aftermath.visible=selected.persistent_red
			if selected.persistent_red: selected._aftermath._process(0)
			for i in 4: await RenderingServer.frame_post_draw
			var label: String=view[0]+"-"+variant
			root.get_texture().get_image().save_png(out+"/"+label+".png")
			records.append({"file":label+".png","camera":[vec(eye.global_basis.x),vec(eye.global_basis.y),vec(eye.global_basis.z),vec(eye.global_position)],
				"player":vec(player.position),"fov":eye.fov,"near":eye.near,"far":eye.far,"viewport":[480,270],
				"motion":selected.aftermath_motion.telemetry(),"hydra":tower.hydra.metrics() if tower.visible else {}})
	var f=FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames":records,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),
		"seed":711,"clock":"World and shader TIME frozen before captures; motion sampled analytically in 0.1s ticks. Fixed numeric cameras; original 3c163b7 owner rendered alongside candidate."},"  ")); f.close()
	Engine.time_scale=1
	print("HYDRA_VIEWS_CAPTURED")
	await game._quit_cleanly(0)
