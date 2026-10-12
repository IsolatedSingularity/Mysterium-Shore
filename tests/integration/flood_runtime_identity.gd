extends SceneTree
## Invoked through the user's actual batch launcher; no production overrides.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var out := OS.get_environment("SHORE_IDENTITY_OUT")
	if out.is_empty() or FileAccess.file_exists(out): quit(2); return
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ritual := game.get_node("ShoreRitual")
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var water := basin.get_node("RedWater") as MeshInstance3D
	for i in 12: await physics_frame
	ritual.set_physics_process(false)
	ritual._begin(); ritual._physics_process(ShoreExperience.RITUAL_SECONDS*0.5)
	player.position=Vector3(30,ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise-3.0,190)
	player.velocity=Vector3.ZERO
	var forced: float=player.forced_upflow
	var greatest_velocity := 0.0
	var start := player.position
	var samples := []
	for i in 75:
		await physics_frame
		greatest_velocity=maxf(greatest_velocity,player.velocity.y)
		if i%5==0: samples.append({"tick":i,"position":str(player.position),"vy":player.velocity.y,"upflow":player.forced_upflow,"underwater":player.underwater_depth})
	var lift := player.position.y-start.y
	game._debug_respawn()
	for i in 4: await physics_frame
	var reset_ok := player.forced_upflow==0 and player.ritual_shake==0 and ShoreRedSeaState.rise==0 and player.underwater_depth==0 and not player.is_in_red_water
	var files := {}
	for path in ["Launch_Mysterium_Shore.bat","project.godot","src/core/experience.gd","src/world/red_sea_state.gd","src/world/chasm_water_boundary.gd","src/world/chasm_basin.gd","src/player/player_controller.gd","src/systems/shore_ritual.gd","shaders/environment/red_tide.gdshader","shaders/environment/chasm_water_boundary.gdshaderinc"]:
		files[path]=FileAccess.get_sha256("res://"+path)
	var result := {"reported_source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"project_root":ProjectSettings.globalize_path("res://"),"executable":OS.get_executable_path(),"process_id":OS.get_process_id(),"arguments":OS.get_cmdline_args(),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"runtime_ritual_seconds":ShoreExperience.RITUAL_SECONDS,"runtime_wave_gain":ShoreRedSeaState.GAIN,"gpu_wave_gain":water.material_override.get_shader_parameter("red_wave_gain"),"boundary_vertices":water.mesh.surface_get_array_len(0),"wall_texture_size":water.material_override.get_shader_parameter("wall_vertices").get_size(),"boundary_seal":water.material_override.get_shader_parameter("water_seal"),"midritual_upflow":forced,"actual_peak_upward_velocity":greatest_velocity,"actual_lift":lift,"transport_samples":samples,"reset_ok":reset_ok,"source_sha256":files}
	result["passed"]=ShoreExperience.RITUAL_SECONDS==37 and ShoreRedSeaState.GAIN==1.02 and greatest_velocity>3.5 and lift>1.0 and reset_ok
	var file := FileAccess.open(out,FileAccess.WRITE); file.store_string(JSON.stringify(result,"  ")); file.close()
	print("FLOOD_RUNTIME_IDENTITY ",JSON.stringify(result))
	await game._quit_cleanly(0 if result.passed else 2)
