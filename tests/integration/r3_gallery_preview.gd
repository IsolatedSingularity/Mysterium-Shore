extends SceneTree
## Identical fixed player views on baseline/candidate; separate short InputMap clips.
var game: Node3D
var player: CharacterBody3D
var eye: Camera3D
var abyss: ShoreAbyss
var out: String
var records := []
var failed := false
var motion_frame := 0
var stage := "fixed"

func _initialize() -> void: call_deferred("run")

func run() -> void:
	out=OS.get_environment("SHORE_R3_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30: await physics_frame
	if "--motion" in OS.get_cmdline_user_args():
		await motion()
	else:
		player.set_physics_process(false)
		game.get_node("ChasmProgression").set_process(false)
		game.get_node("ChasmProgression").force_influence_for_qa(1.0)
		await shot("01-rim",abyss.route_point(0.0),abyss.route_point(0.04))
		await shot("02-upper",abyss.route_point(0.16),abyss.route_point(0.185))
		await shot("03-landing",abyss.route_point(0.365),abyss.route_point(0.39))
		await shot("04-lower",abyss.route_point(0.82),abyss.route_point(0.845))
		await shot("05-basin",abyss.route_point(0.995),game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin").approach[3])
		await shot("06-upward",abyss.route_point(0.57),abyss.route_point(0.53)+Vector3.UP*5)
		# Side-facing walk-height views expose the underside of the next gallery.
		await shot("07-load-path",abyss.route_point(0.72),abyss.route_point(0.72-1.0/1.35)+Vector3.DOWN*3 if 0.72>1.0/1.35 else abyss.route_point(0.73)+Vector3.DOWN*2)
		await shot("08-wall-junction",abyss.route_point(0.37),abyss.excavated_point(0.38*TAU*1.35,42.0))
		# Supplemental views added to expose bearings; retained originals above
		# are never reframed. Baseline and candidate both use these exact recipes.
		var p := abyss.route_point(0.40)
		var d := abyss.route_point(0.401)-p
		var side := Vector3(-d.z,0,d.x).normalized()
		await shot("09-bearing-side",p+side*1.65,abyss.route_point(0.44)-Vector3.UP*1.0)
		await shot("10-under-gallery",abyss.route_point(0.98),abyss.route_point(0.22)-Vector3.UP*3.0)
		await shot("11-entry-return",abyss.route_point(0.055),abyss.route_point(0.02))
		await shot("02-upper-repeat",abyss.route_point(0.16),abyss.route_point(0.185))
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"source":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"physics":game.get_world_3d().direct_space_state.get_class(),"passed":not failed,"frames":records,"motion_frames":motion_frame,"seed":711,"clock_policy":"Fixed still clocks 48 s; TIME frozen by time_scale=0. Motion uses production physics and InputMap at fixed 60 fps; independent staged starts, not full route certification.","human_approved":false},"  "))
	print("R3_PREVIEW_", "FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)

func shot(label: String,at: Vector3,target: Vector3) -> void:
	Engine.time_scale=0
	player.position=at+Vector3.UP*0.85; player.rotation=Vector3.ZERO
	eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
	eye.look_at(target+Vector3.UP*0.8,Vector3.UP)
	game.get_node("ShoreWorld/Ocean")._clock=48
	game.get_node("ShoreWorld/Ocean")._physics_process(0)
	game.get_node("WeatherDirector").set_qa_weather_clock(48)
	game.get_node("WeatherDirector")._process(0)
	game._process(0)
	for i in 12: await process_frame
	await save(label)

func save(label: String) -> void:
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/"+label+".png")
	records.append({"file":label+".png","eye":str(eye.global_transform),"fov":eye.fov,"position":str(player.position),"physics_tick":Engine.get_physics_frames(),"stage":stage,"on_floor":player.is_on_floor()})

func motion() -> void:
	for window in [[0.0,0.055],[0.35,0.39],[0.965,1.0]]:
		stage="descent-"+str(window[0])
		player.position=abyss.route_point(window[0])+Vector3.UP*0.85
		player.velocity=Vector3.ZERO
		for i in 30: await physics_frame
		var first := int(window[0]*640)+1
		var last := mini(641,int(window[1]*640)+1)
		for i in range(first,last+1,2): await walk(abyss._route.route_points[i])
		if window[1]==1.0:
			stage="basin-connection"
			var approach: PackedVector3Array=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin").approach
			await walk(approach[0]); await walk(approach[1]); await walk(approach[2])
			await walk(approach[2].lerp(approach[3],0.2))
			stage="basin-return"
			await walk(approach[2]); await walk(approach[1]); await walk(approach[0])
		stage="return-"+str(window[0])
		for i in range(last,first-1,-2): await walk(abyss._route.route_points[i])

func walk(target: Vector3) -> void:
	if failed: return
	Input.action_press("move_forward")
	var reached := false
	for i in 450:
		var delta := target-player.position
		if Vector2(delta.x,delta.z).length()<0.24: reached=true; break
		player.rotation.y=atan2(-delta.x,-delta.z)
		player._camera_pitch=deg_to_rad(-15)
		await physics_frame
		if i%4==0:
			await save("motion-%05d"%motion_frame); motion_frame+=1
		if absf(delta.y)>4: break
	Input.action_release("move_forward")
	if not reached: failed=true; push_error("R3_TRAVERSAL_FAIL "+str(player.position)+" -> "+str(target))
