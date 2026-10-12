extends "res://tests/integration/flood_intensity_preview.gd"
## Production InputMap diving. Only segment starts relocate; no uniform injection.
var samples := []
var segment := ""
var segment_tick := 0

func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	game.get_node("HUDLayer/ControlHint").hide()
	await simulate("dry",30)
	player.position=Vector3(30,-114.8,220); player.velocity=Vector3.ZERO
	player.rotation.y=0.65; player._camera_pitch=-0.10
	Input.action_press("swim")
	await simulate("float",150)
	Input.action_release("swim")
	await simulate("dive",300)
	check(player.underwater_depth>0.1,"released swim must submerge camera")
	Input.action_press("swim")
	await simulate("surface",240)
	Input.action_release("swim")
	check(player.underwater_depth==0,"held swim must clear underwater treatment")
	game._debug_respawn()
	await simulate("reset",12)
	check_reset()
	# Accessible binding, actual E, followed by ordinary sideways movement.
	player.position=basin.approach[-1]+Vector3(0,1.49,-1.5); player.velocity=Vector3.ZERO
	await simulate("binding",30)
	var binding: Node3D=ocean.signals.red.interaction
	var offset := binding.global_position-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	Input.action_press("interact")
	await simulate("interact",2)
	Input.action_release("interact")
	check(ritual.age>=0 and basin.response_count==1,"input ritual startup")
	Input.action_press("move_right")
	await simulate("ritual",1080)
	Input.action_release("move_right")
	# Supplemental deep rising-water placement, above the real floor. Physics,
	# upflow, camera, classification and uniforms immediately resume normally.
	player.position=Vector3(30,-111.0,220); player.velocity=Vector3.ZERO
	player.rotation.y=0.65; player._camera_pitch=-0.10
	await simulate("deep-rise",180)
	game._debug_respawn(); game._debug_respawn()
	await simulate("final-reset",12)
	check_reset()
	# Ordinary ocean control: same input sequence, unmodified ocean treatment.
	player.position=Vector3(-74,-3.7,40); player.velocity=Vector3.ZERO
	player.rotation.y=0.65; player._camera_pitch=-0.10
	Input.action_press("swim"); await simulate("ocean-float",150)
	Input.action_release("swim"); await simulate("ocean-dive",180)
	check(not player.is_in_red_water,"ocean classified red")
	game._debug_respawn(); await simulate("ocean-reset",12); check_reset()
	var manifest := {"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"frames":records,"samples":samples,"passed":not failed,"seed":711,"viewport":[480,270],"clock_policy":"60 fixed fps. Production physics/process and InputMap; every fourth tick captured. Segment-start relocation explicitly documented in script. No depth/classification/uniform injection. Deep-rise is supplemental relocation during the actual ritual. Shader TIME advances normally; actual camera and clocks recorded. GPU particles may not be deterministic."}
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE); file.store_string(JSON.stringify(manifest,"  ")); file.close()
	print("UNDERWATER_PREVIEW_","FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)

func simulate(label: String, ticks: int) -> void:
	segment=label
	for tick in ticks:
		segment_tick=tick
		await physics_frame
		await process_frame
		if tick%4==0: await capture_live("%s-%03d"%[label,tick/4])
		samples.append(snapshot())

func snapshot() -> Dictionary:
	var state := super.snapshot()
	var water := ShoreRedSeaState.height(eye.global_position,ocean._clock) if ShoreRedSeaState.contains(player.position) else ocean.surface_height(eye.global_position)
	state.merge({"segment":segment,"segment_tick":segment_tick,"eye_y":eye.global_position.y,"water_y":water,"actual_depth":water-eye.global_position.y,"in_water":player.is_in_water,"red_water":player.is_in_red_water,"swimming":player.is_swimming,"held_swim":Input.is_action_pressed("swim"),"held_right":Input.is_action_pressed("move_right"),"post_depth":game._post_material.get_shader_parameter("underwater_depth"),"post_red":game._post_material.get_shader_parameter("red_water"),"position":[player.position.x,player.position.y,player.position.z],"ceiling":player.is_on_ceiling()})
	var weather := game.get_node("WeatherDirector")
	state["fog_red_immersion"]=weather._fog_material.get_shader_parameter("red_immersion")
	state["fog_red_waterline"]=weather._fog_material.get_shader_parameter("red_waterline")
	return state
