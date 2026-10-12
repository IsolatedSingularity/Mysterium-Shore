extends "res://tests/integration/flood_intensity_preview.gd"
## Baseline/candidate share this InputMap route. Only initial placement is staged.
var samples := []
var stage := "warmup"
var frame_index := 0
var rendered := {}
var active := false
var first_under := false
var max_depth := 0.0
var named := {}
var previous_image: Image
var previous_state := {}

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
	RenderingServer.frame_pre_draw.connect(record_render)
	for i in 30: await physics_frame
	if OS.get_environment("SHORE_RESPONSE_STILLS")=="1":
		await fixed_views(); await finish(); return
	player.position=basin.approach[0]+Vector3.UP*0.84; player.velocity=Vector3.ZERO
	look(basin.approach[-1]+Vector3.UP*15)
	active=true; stage="landing"; await advance(45)
	await go(basin.approach[1])
	var inward: Vector3=(basin.approach[5]-basin.approach[2]).normalized(); inward.y=0; inward=inward.normalized()
	await go(basin.approach[2]-inward*0.35)
	# Jump diagonally clear of the stair side, rather than landing on its ramp
	# and mistaking the later walking water entry for an airborne crossing.
	var across := Vector3(-inward.z,0,inward.x)
	stage="jump"; look(basin.approach[2]+inward*10+across*14+Vector3.DOWN*3)
	Input.action_press("sprint"); Input.action_press("move_forward"); Input.action_press("swim")
	await advance(2); Input.action_release("swim")
	await advance(180); Input.action_release("sprint"); Input.action_release("move_forward")
	check(first_under,"jump did not actually submerge camera")
	stage="deep-approach"
	await go(basin.approach[5]+inward*5)
	for i in 660:
		if max_depth>7.0: break
		await advance(1)
	var binding: Node3D=ocean.signals.red.interaction
	var outward: Vector3=basin.approach[2]-binding.global_position; outward.y=0; outward=outward.normalized()
	await go(binding.global_position+outward*1.65)
	look(binding.global_position); await advance(12)
	check(eye.global_position.distance_to(binding.global_position)<2.5,"binding unreachable")
	stage="binding"
	Input.action_press("interact"); await advance(2); Input.action_release("interact")
	check(ritual.age>=0 and ocean.signals.red.collected,"E failed")
	stage="lift"; look(binding.global_position+Vector3.UP*7)
	await advance(18*60)
	stage="recovery"
	var key := InputEventKey.new(); key.physical_keycode=KEY_R; key.pressed=true
	Input.parse_input_event(key); await advance(45); check_reset()
	check(max_depth>6.8,"no approximately 7 m ordinary depth")
	await finish()

func look(at: Vector3) -> void:
	var offset := at-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())

func go(target: Vector3) -> void:
	Input.action_press("move_forward")
	for i in 1800:
		var offset := target-player.position
		if Vector2(offset.x,offset.z).length()<0.24: break
		look(target+Vector3.UP*0.6); await advance(1)
	Input.action_release("move_forward")
	check(Vector2(target.x-player.position.x,target.z-player.position.z).length()<0.5,"waypoint "+str(target)+" from "+str(player.position))

func record_render() -> void:
	if not active: return
	var water := ShoreRedSeaState.height(eye.global_position,ocean._clock)
	var s := snapshot()
	var water_material := basin.get_node("RedWater").material_override as ShaderMaterial
	s["gpu_rise"]=water_material.get_shader_parameter("rise")
	s["gpu_clock"]=water_material.get_shader_parameter("sea_clock")
	s["gpu_disturbance_age"]=water_material.get_shader_parameter("disturbance_age")
	s.merge({"frame":frame_index,"stage":stage,"position":[player.position.x,player.position.y,player.position.z],"vy":player.velocity.y,"real_vy":player.get_real_velocity().y,"water_y":water,"raw_depth":maxf(0,water-eye.global_position.y),"signed_depth":water-eye.global_position.y,"body_water":player.is_in_water,"body_red":player.is_in_red_water,"ceiling":player.is_on_ceiling(),"post_depth":game._post_material.get_shader_parameter("underwater_depth"),"post_red":game._post_material.get_shader_parameter("red_water"),"fog_immersion":game.get_node("WeatherDirector")._fog_material.get_shader_parameter("red_immersion"),"fog_waterline":game.get_node("WeatherDirector")._fog_material.get_shader_parameter("red_waterline")})
	if player.has_method("update_camera_water_state"):
		s["camera_red"]=player.camera_in_red_water
		s["camera_immersion"]=player.camera_immersion
		s["dither_depth"]=game._post_material.get_shader_parameter("chasm_depth")
		s["deep_dither_amplitude"]=game._post_material.get_shader_parameter("deep_dither_amplitude")
		s["rise_velocity"]=ShoreRedSeaState.rise_velocity
	rendered=s

func save_image(label: String,img: Image,state: Dictionary) -> void:
	check(img.get_size()==Vector2i(480,270) and img.save_png(out+"/"+label+".png")==OK,"image "+label)
	records.append({"file":label+".png","state":state.duplicate(true)})

func advance(count: int) -> void:
	for i in count:
		await RenderingServer.frame_post_draw
		if rendered.is_empty(): continue
		var img := root.get_texture().get_image()
		samples.append(rendered.duplicate(true)); max_depth=maxf(max_depth,float(rendered.raw_depth))
		if frame_index%2==0: save_image("route-%05d"%(frame_index/2),img,rendered)
		if rendered.raw_depth>0 and not first_under:
			first_under=true
			if previous_image!=null: save_image("last-above",previous_image,previous_state)
			save_image("first-under",img,rendered)
		for level in [3.0,7.0]:
			var label := "depth-"+str(int(level))
			if rendered.raw_depth>=level and not named.has(label):
				named[label]=true; save_image(label,img,rendered)
		for age in [0.0,2.0,4.0,8.0,12.0,16.0]:
			var label := "ritual-"+str(int(age))
			if ritual.age>=age and not named.has(label):
				named[label]=true; save_image(label,img,rendered)
		previous_image=img; previous_state=rendered.duplicate(true); frame_index+=1

func fixed_views() -> void:
	# Separately labelled relocation diagnostics, never movement/immersion proof.
	player.set_physics_process(false); ritual.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	Engine.time_scale=0; game.process_mode=Node.PROCESS_MODE_DISABLED
	var mid: Vector3=game.get_node("ShoreWorld/Abyss").route_point(0.55)+Vector3.UP*0.84
	for view in [["mid-gallery",mid,Vector3(0,mid.y-8,196),-1.0],
		["deep-chasm",Vector3(60,-108,245),Vector3(6,-105,199),-1.0],
		["lighthouse-deep",Vector3(60,-98,245),Vector3(0,40,196),-1.0],
		["lighthouse-finale",Vector3(60,-82,245),Vector3(0,40,196),32.595238],
		["coast-control",Vector3(-20,1,28),Vector3(0,25,196),-1.0]]:
		ritual.reset_effects(); player.position=view[1]; player.velocity=Vector3.ZERO
		player._environment_clock=11.0; player.set_abyss_influence(0 if view[0]=="coast-control" else 1)
		look(view[2]); player._update_head_bob(0,0,0)
		eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		if view[3]>=0: ritual._begin(); ritual._physics_process(view[3])
		ocean._clock=48; basin.response_age=view[3]
		ShoreRedSeaState.disturbance_clock=48-view[3] if view[3]>=0 else -1000
		var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
		tower.update_abyss_watch(0 if view[0]=="coast-control" else 1,eye.global_position); tower._process(0)
		game._process(0); basin._physics_process(0)
		game.get_node("WeatherDirector")._clock=48; game.get_node("WeatherDirector")._process(0)
		stage=view[0]; active=true
		for i in 4: await RenderingServer.frame_post_draw
		save_image(view[0],root.get_texture().get_image(),rendered)
		if player.has_method("update_camera_water_state") and view[0] in ["mid-gallery","deep-chasm"]:
			# Same 69-degree eye, frozen time/state; isolate only dither amplitude.
			game._post_material.set_shader_parameter("deep_dither_amplitude",0.80)
			for i in 4: await RenderingServer.frame_post_draw
			save_image(view[0]+"-dither080-control",root.get_texture().get_image(),rendered)
			game._post_material.set_shader_parameter("deep_dither_amplitude",1.08)
	active=false; Engine.time_scale=1

func finish() -> void:
	active=false
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"passed":not failed,"frames":records,"samples":samples,"max_depth":max_depth,"clock_policy":"60 Hz fixed timestep. Route: initial last-landing placement only, normal InputMap jump/movement/E/R; no later relocation, forced immersion, camera translation or injected FOV. Per-render pre_draw state and post_draw images. Stills mode is separately relocated/frozen diagnostic. Audio Dummy; not listened."},"  ")); file.close()
	print("WATER_RESPONSE_","FAIL" if failed else "PASS"," frames=",frame_index," depth=",max_depth)
	await game._quit_cleanly(2 if failed else 0)
