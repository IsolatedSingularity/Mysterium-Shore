extends SceneTree
## One frozen scene; only the postprocess shader's Bayer amplitude differs.
const ROOT := "res://artifacts/qa/r1-dither/"
var OUT := ROOT+"root-080-20261011/"
var game: Node3D
var eye: Camera3D
var tower: ShoreLighthouse
var records: Array=[]
var failed := false
var capture_motion := false
func _initialize() -> void: call_deferred("run")

func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--run="): OUT=ROOT+arg.trim_prefix("--run=")+"/"
		if arg=="--motion": capture_motion=true
	if DirAccess.dir_exists_absolute(OUT): push_error("Refusing evidence overwrite"); quit(2); return
	DirAccess.make_dir_recursive_absolute(OUT)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	eye=game.get_node("Player/FirstPersonCamera")
	tower=game.get_node("ShoreWorld/LighthouseLandmark")
	for i in 30: await process_frame
	Engine.time_scale=0.0
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var current: Shader=game._post_material.shader
	var before:=Shader.new(); before.code=FileAccess.get_file_as_string(ROOT+"before-065.gdshader").replace("\r\n","\n")
	if current.code.replace("\r\n","\n")!=before.code.replace("threshold*0.65","threshold*0.80"):
		push_error("Shader differs beyond admitted amplitude"); Engine.time_scale=1.0; await game._quit_cleanly(2); return
	var world:=game.get_node("ShoreWorld")
	var abyss:=world.get_node("Abyss")
	# Existing gameplay QA viewpoints, independent of the changed shader.
	var views: Array=[
		["01-coastal-road",Vector3(world.road_center(8.0),0.84,8),Vector3(world.road_center(20.0),0.6,20),0.0],
		["02-dark-gallery",abyss.route_point(0.5)+Vector3.UP*0.84,abyss.route_point(0.53)+Vector3.UP,1.0],
		["03-red-chamber",Vector3(8,-111,188),Vector3(6,-114,199),1.0],
		["04-lighthouse-acquisition",Vector3(world.road_center(90.0),1,90),Vector3.ZERO,ShoreChasmProgression.influence_for_z(90.0)]
	]
	for view in views:
		game.get_node("ShoreRitual").reset_effects()
		game._frame_target(view[1],view[2])
		if view[0]=="04-lighthouse-acquisition":
			var forward:=Vector3(-0.832731,0,0.553678).normalized()
			eye.global_basis=Basis.looking_at((forward+Vector3.UP).normalized(),Vector3.UP)
		game.get_node("ChasmProgression").force_influence_for_qa(view[3])
		tower.update_abyss_watch(view[3],eye.global_position); tower._process(0)
		game._process(0); game.get_node("WeatherDirector")._process(0)
		game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")._physics_process(0)
		# Allow deferred renderer updates after relocating the frozen camera.
		for i in 30: await process_frame
		var reference: Dictionary={}
		# Interleaved repeats expose unfrozen simulation, shader TIME or draw history.
		for variant in ["before","after","before-repeat","after-repeat"]:
			game._post_material.shader=before if variant.begins_with("before") else current
			for i in 4: await process_frame
			await RenderingServer.frame_post_draw
			var state:=snapshot()
			if reference.is_empty(): reference=state
			elif state!=reference: failed=true; push_error("Unmatched camera/state/uniforms: "+view[0])
			var file: String=variant+"-"+view[0]+".png"
			var img:=root.get_texture().get_image()
			if img.get_size()!=Vector2i(480,270) or img.save_png(OUT+file)!=OK: failed=true
			records.append({"view":view[0],"variant":variant,"file":file,"state":state})
		print("DITHER_PAIR ",view[0])
	game._post_material.shader=current
	var source_hashes: Dictionary={}
	for path in ["shaders/post/postprocess.gdshader","src/world/lighthouse_system.gd","project.godot","tests/integration/dither_preview.gd"]:
		source_hashes[path]=FileAccess.get_sha256("res://"+path)
	var manifest:={"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"seed":711,"warmup_frames":30,"view_settle_frames":30,"clock_policy":"fixed-fps warmup, then Engine.time_scale=0 and disabled simulation; paired interleaved repeats","daylight_override":0.12,"amplitude_before":0.65,"amplitude_after":0.80,"viewport":[480,270],"human_approved":false,"matched_state":not failed,"frames":records}
	manifest["source_commit"]=OS.get_environment("SHORE_CAPTURE_COMMIT")
	manifest["source_sha256"]=source_hashes
	manifest["baseline_shader_sha256"]=FileAccess.get_sha256(ROOT+"before-065.gdshader")
	manifest["motion_sample"]={"requested":capture_motion,"comparison":false,"description":"Candidate-only 3-second ordinary forward input on coastal road, 60 fixed FPS; 45 raw frames. Not temporal acceptance."}
	var f:=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE); f.store_string(JSON.stringify(manifest,"  ")); f.close()
	print("DITHER_CAPTURE_", "FAIL" if failed else "PASS")
	Engine.time_scale=1.0
	if capture_motion and not failed:
		game.process_mode=Node.PROCESS_MODE_INHERIT
		game.get_node("ChasmProgression").set_process(true)
		game.get_node("ShoreRitual").set_physics_process(true)
		game._frame_target(views[0][1],views[0][2])
		# _frame_target deliberately disables controller physics for still captures.
		game.get_node("Player").set_physics_process(true)
		game.get_node("ChasmProgression").force_influence_for_qa(0.0)
		for i in 30: await physics_frame
		var start: Vector3=game.get_node("Player").global_position
		Input.action_press("move_forward")
		for tick in 180:
			await physics_frame
			if tick%4==0:
				await RenderingServer.frame_post_draw
				if root.get_texture().get_image().save_png(OUT+"motion-%03d.png"%(tick/4))!=OK: failed=true
		Input.action_release("move_forward")
		var finish: Vector3=game.get_node("Player").global_position
		if start.distance_to(finish)<=1.0: failed=true; push_error("Motion sample did not move")
		manifest["motion_sample"]["start"]=str(start)
		manifest["motion_sample"]["finish"]=str(finish)
		manifest["motion_sample"]["displacement"]=start.distance_to(finish)
		manifest["motion_sample"]["completed"]=not failed
		f=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE); f.store_string(JSON.stringify(manifest,"  ")); f.close()
		print("DITHER_MOTION_", "FAIL" if failed else "PASS", " displacement=",start.distance_to(finish))
	await game._quit_cleanly(2 if failed else 0)

func snapshot() -> Dictionary:
	var t:=eye.global_transform
	var uniforms: Dictionary={}
	for item in game._post_material.shader.get_shader_uniform_list():
		if item.name!="screen_texture": uniforms[item.name]=str(game._post_material.get_shader_parameter(item.name))
	return {"camera":[t.basis.x.x,t.basis.x.y,t.basis.x.z,t.basis.y.x,t.basis.y.y,t.basis.y.z,t.basis.z.x,t.basis.z.y,t.basis.z.z,t.origin.x,t.origin.y,t.origin.z],"fov":eye.fov,"near":eye.near,"far":eye.far,"uniforms":uniforms,"weather_clock":game.get_node("WeatherDirector")._clock,"ocean_clock":game.get_node("ShoreWorld/Ocean")._clock,"acquisition":tower.acquisition,"head":str(tower._head_pose),"spine":str(tower._spine_poses),"pressure":tower.finale_pressure,"ritual_age":game.get_node("ShoreRitual").age,"flood_rise":ShoreRedSeaState.rise,"foundation_radius":tower.foundation_radius,"lower_body_radii":str(tower.lower_body_radii),"upper_body_radii":str(tower.upper_body_radii)}
