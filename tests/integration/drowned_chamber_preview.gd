extends "res://tests/integration/flood_intensity_preview.gd"
## One declared start on the existing last landing. All subsequent translation
## uses production InputMap movement, swimming, gravity and collision.
var tick := 0
var samples := []
var max_depth := 0.0
var stage := "landing"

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
	for i in 30: await physics_frame
	player.position=basin.approach[0]+Vector3.UP*0.84; player.velocity=Vector3.ZERO
	look(basin.approach[-1]+Vector3.UP*15)
	await advance(45)
	await capture_live("01-last-dry-landing")
	stage="stair-entry"
	await swim_to(basin.approach[1],false)
	await swim_to(basin.approach[2],false)
	look(basin.approach[4])
	await advance(12) # Let production head-look apply the requested stair view.
	await capture_live("02-submerged-stair-flight")
	await swim_to(basin.approach[4],false)
	await swim_to(basin.approach[5],false)
	look(basin.approach[2]+Vector3.UP*1)
	await advance(12)
	await capture_live("05-stair-return")
	var binding: Node3D=ocean.signals.red.interaction
	var outward: Vector3 = basin.approach[2]-binding.global_position; outward.y=0; outward=outward.normalized()
	stage="submerged-approach"
	await swim_to(binding.global_position+outward*16,false)
	look(binding.global_position+Vector3.UP*4)
	await advance(12)
	await capture_live("03-ordinary-submerged-approach")
	await swim_to(binding.global_position+outward*6,false)
	look(binding.global_position+Vector3.UP*4)
	await advance(12)
	await capture_live("04-buried-relic")
	stage="binding"
	await swim_to(binding.global_position+outward*1.65,false)
	look(binding.global_position)
	await advance(12)
	await capture_live("supplemental-binding-contact")
	check(eye.global_position.distance_to(binding.global_position)<2.5,"binding reachable by continuous input")
	Input.action_press("interact"); await advance(2); Input.action_release("interact")
	check(ocean.signals.red.collected and ritual.age>=0,"production E starts ritual")
	var start_y := player.position.y
	stage="flood-startup"
	await advance(270)
	await capture_live("06-flood-startup")
	await advance(270)
	check(player.position.y>start_y+3,"actual initial lift")
	check(max_depth>5.0,"ordinary camera reaches deep bed")
	stage="cancel-recovery"
	var key := InputEventKey.new(); key.physical_keycode=KEY_R; key.pressed=true
	Input.parse_input_event(key); await advance(45)
	check_reset()
	check(game.get_node("ShoreExploration")._hint_age<0,"hint reset cleanup")
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"passed":not failed,"frames":records,"samples":samples,"max_ordinary_depth":max_depth,"viewport":[480,270],"seed":711,"clock_policy":"Production clocks, physics and InputMap at 60Hz. Only initial placement on last dry landing; no later relocation, immersion injection, altered forces or FOV. Mouse-equivalent yaw/pitch steering. Every fourth physics tick captured. Audio Dummy; no listening."},"  ")); file.close()
	print("DROWNED_PREVIEW_","FAIL" if failed else "PASS"," depth=",max_depth)
	await game._quit_cleanly(2 if failed else 0)

func look(at: Vector3) -> void:
	var offset := at-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())

func swim_to(target: Vector3, rise: bool) -> void:
	if rise: Input.action_press("swim")
	Input.action_press("move_forward")
	for i in 3000:
		var offset := target-player.position
		if Vector2(offset.x,offset.z).length()<0.24: break
		look(target+Vector3.UP*0.6)
		await advance(1)
	Input.action_release("move_forward"); Input.action_release("swim")
	check(Vector2(target.x-player.position.x,target.z-player.position.z).length()<0.5,"route target "+str(target)+" from "+str(player.position))

func advance(count: int) -> void:
	for i in count:
		await physics_frame; await process_frame
		max_depth=maxf(max_depth,player.underwater_depth)
		if tick%4==0: await capture_live("route-%05d"%(tick/4))
		tick+=1
		var s := snapshot()
		s.merge({"stage":stage,"position":[player.position.x,player.position.y,player.position.z],"post_depth":game._post_material.get_shader_parameter("underwater_depth"),"post_red":game._post_material.get_shader_parameter("red_water"),"hint":game.get_node("ShoreExploration")._prompt.text,"hint_alpha":game.get_node("ShoreExploration")._prompt.modulate.a,"fog_immersion":game.get_node("WeatherDirector")._fog_material.get_shader_parameter("red_immersion")})
		samples.append(s)
