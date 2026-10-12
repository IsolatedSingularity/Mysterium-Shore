extends SceneTree
## Matched production-camera water preview. No artistic acceptance in this test.
const BASE := "res://artifacts/qa/visual/r2-boundary-20261011/"
var out := BASE+"preview/"
var game: Node3D
var eye: Camera3D
var basin: Node3D
var ocean: ShoreOcean
var ritual: Node
var water: MeshInstance3D
var records := []
var failed := false
var baseline_shader: Shader
var candidate_mesh: Mesh
var candidate_material: ShaderMaterial
var baseline_mesh: PlaneMesh
var baseline_material: ShaderMaterial

func _initialize() -> void: call_deferred("run")
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--run="): out=BASE+arg.trim_prefix("--run=")+"/"
	if DisplayServer.get_name()=="headless" or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	ritual=game.get_node("ShoreRitual"); ritual.set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	eye=game.get_node("Player/FirstPersonCamera")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	ocean=game.get_node("ShoreWorld/Ocean")
	water=basin.get_node("RedWater")
	candidate_mesh=water.mesh; candidate_material=water.material_override
	baseline_mesh=PlaneMesh.new(); baseline_mesh.size=Vector2(216,216)
	baseline_mesh.subdivide_width=144; baseline_mesh.subdivide_depth=144
	baseline_shader=Shader.new(); baseline_shader.code=FileAccess.get_file_as_string(BASE+"baseline-red_tide.gdshader")
	baseline_material=ShaderMaterial.new(); baseline_material.shader=baseline_shader
	baseline_material.set_shader_parameter("waves",PackedVector4Array(ShoreSeaState.WAVES))
	for i in 30: await process_frame
	Engine.time_scale=0; game.process_mode=Node.PROCESS_MODE_DISABLED
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	# The accepted R1 chamber camera, then route-derived standing viewpoints.
	await pair("01-rest-chamber",-1,Vector3(8,-111,188),Vector3(6,-114,199),false)
	for rise in [0.0,6.0,12.0,18.0,24.0]:
		var closest := Vector3.ZERO; var error := INF
		for p in abyss._route.route_points:
			var distance: float=absf(p.y-(ShoreRedSeaState.LEVEL+rise+2.0))
			if distance<error: closest=p; error=distance
		await pair("02-route-rise-%02d"%int(rise),age_for_rise(rise),closest+Vector3.UP*0.84,Vector3(0,ShoreRedSeaState.LEVEL+rise,196),false)
	await pair("03-underwater",19.0,Vector3(60,-105,245),Vector3(0,-101.5,196),false)
	# Separate diagnostic makes the square exterior and rock overlap inspectable.
	await pair("04-diagnostic-oblique",19.0,Vector3(145,-60,340),Vector3(0,-102.5,196),true)
	# Same accessible gallery anchor throughout a short mid-rise sample.
	var motion_at := abyss.route_point(0.86)+Vector3.UP*0.84
	var motion_target := Vector3(0,-102.5,196)
	for frame in 61:
		var age := 17.0+float(frame)/15.0
		set_state(age,motion_at,motion_target)
		water.mesh=candidate_mesh; water.material_override=candidate_material
		for i in 2: await process_frame
		await RenderingServer.frame_post_draw
		var file := "motion-%03d.png"%frame
		root.get_texture().get_image().save_png(out+file)
		records.append({"file":file,"variant":"candidate-motion","state":snapshot(),"sha256":FileAccess.get_sha256(out+file)})
	var manifest := {"source_commit":OS.get_environment("SHORE_CAPTURE_COMMIT"),"baseline_commit":"938ab18311e022e41d515f27e45b22e002ea0081","engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),"physics":game.get_world_3d().direct_space_state.get_class(),"viewport":[480,270],"seed":711,"warmup_frames":30,"settle_frames":30,"clock_policy":"Frozen shader TIME and scene after fixed-fps warmup; sea/weather clocks explicitly 11+ritual age. Motion: production ritual age 17..21, 15 fps, fixed gallery camera. Staged preview, not ordinary-input journey.","baseline_shader_sha256":FileAccess.get_sha256(BASE+"baseline-red_tide.gdshader"),"human_approved":false,"frames":records,"passed":not failed}
	var hashes := {}
	for path in ["src/world/chasm_water_boundary.gd","src/world/chasm_basin.gd","shaders/environment/red_tide.gdshader","shaders/environment/chasm_water_boundary.gdshaderinc","src/world/abyss_system.gd","src/world/lighthouse_system.gd","src/player/player_controller.gd","src/systems/shore_ritual.gd","shaders/post/postprocess.gdshader","project.godot","tests/integration/chasm_water_preview.gd"]:
		hashes[path]=FileAccess.get_sha256("res://"+path)
	manifest["source_sha256"]=hashes
	var f := FileAccess.open(out+"manifest.json",FileAccess.WRITE); f.store_string(JSON.stringify(manifest,"  ")); f.close()
	print("R2_PREVIEW_","FAIL" if failed else "PASS"," frames=",records.size())
	Engine.time_scale=1
	await game._quit_cleanly(2 if failed else 0)

func age_for_rise(rise: float) -> float:
	if rise==0: return -1.0
	var low := ShoreExperience.FLOOD_START_SECONDS; var high := ShoreExperience.FLOOD_END_SECONDS
	for iteration in 40:
		var mid := (low+high)*0.5
		if smoothstep(ShoreExperience.FLOOD_START_SECONDS,ShoreExperience.FLOOD_END_SECONDS,mid)*ShoreExperience.FLOOD_RISE_METRES<rise: low=mid
		else: high=mid
	return (low+high)*0.5

func set_state(age: float, at: Vector3, target: Vector3) -> void:
	ritual.reset_effects()
	eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT; eye.rotation=Vector3.ZERO
	game._frame_target(at,target)
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	if age>=0: ritual._begin(); ritual._physics_process(age)
	ocean._clock=11.0+maxf(age,0)
	basin.response_age=age; ShoreRedSeaState.disturbance_clock=11.0 if age>=0 else -1000.0
	var player := game.get_node("Player") as ShorePlayer
	player.is_in_red_water=ShoreRedSeaState.contains(player.position) and player.position.y-0.72<ShoreRedSeaState.height(player.position,ocean._clock)
	player.underwater_depth=maxf(0,ShoreRedSeaState.height(eye.global_position,ocean._clock)-eye.global_position.y) if player.is_in_red_water else 0.0
	var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	tower.update_abyss_watch(1.0,eye.global_position); tower._process(0)
	game._process(0)
	game.get_node("WeatherDirector")._clock=ocean._clock
	game.get_node("WeatherDirector")._process(0)
	for material in [candidate_material,baseline_material]:
		water.material_override=material; basin._physics_process(0)

func snapshot() -> Dictionary:
	var t := eye.global_transform
	var uniforms := {}
	for name in ["sea_clock","disturbance_age","rise","agitation","waves"]:
		uniforms[name]=str(candidate_material.get_shader_parameter(name))
	return {"camera":[t.basis.x.x,t.basis.x.y,t.basis.x.z,t.basis.y.x,t.basis.y.y,t.basis.y.z,t.basis.z.x,t.basis.z.y,t.basis.z.z,t.origin.x,t.origin.y,t.origin.z],"fov":eye.fov,"near":eye.near,"far":eye.far,"rise":ShoreRedSeaState.rise,"ritual_age":ritual.age,"ocean_clock":ocean._clock,"weather_clock":game.get_node("WeatherDirector")._clock,"disturbance_clock":ShoreRedSeaState.disturbance_clock,"water_uniforms":uniforms,"underwater_depth":game.get_node("Player").underwater_depth,"daylight":game._qa_daylight}

func pair(label: String,age: float,at: Vector3,target: Vector3,diagnostic: bool) -> void:
	set_state(age,at,target)
	var reference := snapshot()
	for variant in ["before","after","before-repeat","after-repeat"]:
		water.mesh=baseline_mesh if variant.begins_with("before") else candidate_mesh
		water.material_override=baseline_material if variant.begins_with("before") else candidate_material
		for i in 30: await process_frame
		await RenderingServer.frame_post_draw
		if snapshot()!=reference: failed=true; push_error("Unmatched state: "+label)
		var file: String=variant+"-"+label+".png"
		var img := root.get_texture().get_image()
		if img.get_size()!=Vector2i(480,270) or img.save_png(out+file)!=OK: failed=true
		records.append({"file":file,"view":label,"variant":variant,"diagnostic":diagnostic,"state":snapshot(),"sha256":FileAccess.get_sha256(out+file)})
	print("R2_PAIR ",label)
