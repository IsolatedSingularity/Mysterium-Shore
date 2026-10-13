extends SceneTree
func _initialize() -> void: call_deferred("run")
func vec(v: Vector3) -> Array: return [v.x,v.y,v.z]
func run() -> void:
	var out := OS.get_environment("SHORE_HYDRA_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game._qa_daylight=0.12; AudioServer.set_bus_mute(0,true)
	for i in 30: await physics_frame
	game._debug_respawn()
	var player=game.get_node("Player"); var eye=player.get_node("FirstPersonCamera")
	var tower=game.get_node("ShoreWorld/LighthouseLandmark")
	game.process_mode=Node.PROCESS_MODE_DISABLED; Engine.time_scale=0
	var records := []
	var views := [["road",Vector3(game._world.road_center(75),0.85,75),PI-2.2,70.0],
		["coast",Vector3(-20,1,28),1.35,68.0],
		["rim",Vector3(game._world.road_center(139),0.85,139),PI-2.2,70.0],
		["principal",Vector3(game._world.road_center(-31)-0.8,0.85,-31),PI-0.985,30.0],
		["distant",Vector3(-20,1,28),2.80,16.0]]
	for view in views:
		player.position=view[1]; player.rotation.y=view[2]; player._camera_pitch=deg_to_rad(view[3])
		player._update_head_bob(0,0,0); eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		game._process(0)
		tower.aftermath_motion=load("res://src/world/lighthouse_aftermath.gd").new()
		tower.persistent_red=false; tower.update_abyss_watch(0,eye.global_position)
		tower._aftermath.hide()
		for i in 4: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+view[0]+"-pre.png")
		tower.persistent_red=true; tower.aftermath_motion.begin(711,true); tower.aftermath_motion.begin_growth(tower.hydra_growth_seconds)
		tower._aftermath.age=0
		if tower._aftermath.get("_motion_clock")!=null:
			tower._aftermath._motion_clock=0; tower._aftermath._remainder=0
			for i in 8: tower._aftermath._angles[i]=Vector2.ZERO; tower._aftermath._velocities[i]=Vector2.ZERO
		for tick in 620:
			tower.update_abyss_watch(0,eye.global_position); tower._process(0.1); tower._aftermath._process(0.1)
			if tick not in [279,329,389,419,449,509,589]: continue
			for i in 4: await RenderingServer.frame_post_draw
			var label: String=view[0]+"-%03d"%(tick+1)
			root.get_texture().get_image().save_png(out+"/"+label+".png")
			records.append({"file":label+".png","camera":[vec(eye.global_basis.x),vec(eye.global_basis.y),vec(eye.global_basis.z),vec(eye.global_position)],
				"fov":eye.fov,"motion":tower.aftermath_motion.telemetry(),"attention":tower.attention_metrics(),"horizon_age":tower._aftermath.age,"horizon_clock":tower._aftermath.get("_motion_clock"),"hydra":tower.hydra.metrics(),"secondary_seat":[vec(tower.hydra.poses[-1].basis.x),vec(tower.hydra.poses[-1].basis.y),vec(tower.hydra.poses[-1].basis.z)],"origins":[vec(tower._watch_origin.global_position),vec(tower.hydra.optical.global_position)]})
	var f=FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"frames":records,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),
		"seed":711,"clock":"World and shader TIME frozen; runtime pose/state/horizon ticked at 0.1s. Identical numeric cameras across versions. Distant view adds a declared fixed horizon camera, not compensation."},"  ")); f.close()
	Engine.time_scale=1; print("PERSONA_VIEWS_CAPTURED"); await game._quit_cleanly(0)
