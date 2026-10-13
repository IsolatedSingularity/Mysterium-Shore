extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var out := OS.get_environment("SHORE_AFTERMATH_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	for i in 30: await physics_frame
	game._debug_respawn()
	var player: ShorePlayer=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var tower: ShoreLighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	var baseline=load("res://artifacts/qa/aftermath-lighthouse/history/baseline_lighthouse.gd").new()
	game.add_child(baseline); baseline.build()
	baseline.set_process(false); baseline._aftermath.hide()
	game.process_mode=Node.PROCESS_MODE_DISABLED; Engine.time_scale=0
	var spawn: Vector3=player.position
	var records := []
	for view in [["respawn-principal",spawn,-0.985,30.0],["coast",Vector3(-20,1,28),-0.985,30.0],
		["rim",Vector3(game._world.road_center(139),0.85,139),-0.985,30.0],
		["respawn-upper",spawn,-0.985,65.0],["skyline-gap",spawn,-2.2,30.0]]:
		player.position=view[1]; player.rotation.y=view[2]+PI; player._camera_pitch=deg_to_rad(view[3])
		player._update_head_bob(0,0,0); eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		game._process(0)
		for variant in ["pre","candidate-pre","accepted","candidate","spasm"]:
			tower.visible=variant in ["candidate-pre","candidate","spasm"]
			baseline.visible=not tower.visible
			baseline._aftermath.hide()
			var selected = tower if tower.visible else baseline
			selected.persistent_red=variant not in ["pre","candidate-pre"]
			selected.finale_pressure=0
			if tower.visible:
				tower.aftermath_motion=preload("res://src/world/lighthouse_aftermath.gd").new()
				if variant!="candidate-pre":
					tower.aftermath_motion.begin(711,true)
					tower.aftermath_motion.advance(0.65 if variant=="spasm" else 10.0)
			selected.update_abyss_watch(0,eye.global_position)
			selected._aftermath.revealed=variant not in ["pre","candidate-pre"]; selected._aftermath.age=20
			selected._aftermath.visible=variant not in ["pre","candidate-pre"]
			if variant not in ["pre","candidate-pre"]: selected._aftermath._process(0)
			for i in 4: await RenderingServer.frame_post_draw
			var label: String=view[0]+"-"+variant
			root.get_texture().get_image().save_png(out+"/"+label+".png")
			records.append({"file":label+".png","camera":[vec(eye.global_basis.x),vec(eye.global_basis.y),vec(eye.global_basis.z),vec(eye.global_position)],"fov":eye.fov,"near":eye.near,"far":eye.far,"viewport":[480,270],"tip":rad_to_deg(selected._spine_angles[-1]),"approach_offset":str(selected._approach_offset),"aftermath":tower.aftermath_motion.telemetry() if tower.visible else {}})
	var f=FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames":records,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"clock":"Frozen simulation and shader TIME, same camera per variant; sky/weather shared. Fresh rendering of canonical principal source."},"  ")); f.close()
	Engine.time_scale=1
	print("AFTERMATH_VIEWS_CAPTURED")
	await game._quit_cleanly(0)

func vec(v: Vector3) -> Array: return [v.x,v.y,v.z]
