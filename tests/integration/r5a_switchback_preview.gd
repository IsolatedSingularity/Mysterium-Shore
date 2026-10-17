extends SceneTree
## Actual current main scene, unchanged camera/weather, isolated local construction.
var game: Node3D
var player: ShorePlayer
var sample: Node3D
var out:=OS.get_environment("R5A_OUT")
var failures: Array[String]=[]
var movement: Array=[]
var views: Array=[]
var walk_frames: Array=[]
func _initialize() -> void: run.call_deferred()
func run() -> void:
	if out.is_empty(): out="res://artifacts/r5a/preview"
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	for i in 30:await physics_frame
	player=game.get_node("Player")
	player._automated_input=true
	var terrain: ShoreTerrain=game.get_node("ShoreWorld/Terrain")
	sample=preload("res://scenes/prototypes/r5a_switchback.gd").new()
	terrain.add_child(sample);sample.build(terrain,game._world.road_center)
	var old: ShoreHillRoute=terrain.get_node("HillMaintenanceSteps")
	var candidate:=not "--baseline" in OS.get_cmdline_user_args()
	if candidate:
		old.visible=false
		for shape in old.find_children("*","CollisionShape3D",true,false):shape.disabled=true
	else:
		sample.visible=false
		for shape in sample.find_children("*","CollisionShape3D",true,false):shape.disabled=true
	game._qa_daylight=0.26
	game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110.0)
	game._weather._wetness=0.65;game._weather._film=0.35
	game._weather._apply_weather()
	if candidate:
		for p in sample.route:
			if not p.is_finite():failures.append("nonfinite route")
		for bearing in sample.bearings:
			if bearing.bottom>terrain.ground.height(bearing.x,bearing.z):failures.append("floating bearing")
	if candidate and (DisplayServer.get_name()=="headless" or "--walk" in OS.get_cmdline_user_args()):
		player.position=sample.route[0]+Vector3.UP*0.9;player.velocity=Vector3.ZERO
		for i in 30:await physics_frame
		walk_frames.append({"event":"continuous_walk_begin","frame":Engine.get_process_frames()})
		for target in sample.route:await walk(target)
		for k in range(sample.route.size()-2,-1,-1):await walk(sample.route[k])
		walk_frames.append({"event":"continuous_walk_end","frame":Engine.get_process_frames()})
		# Both traversable lanes, including every reversal corner, no teleport per join.
		var lanes: Array=[] if "--movie-once" in OS.get_cmdline_user_args() else [-0.6,0.6]
		for lane in lanes:
			for target in sample.route:await walk(target+Vector3(lane,0,0))
			for k in range(sample.route.size()-2,-1,-1):await walk(sample.route[k]+Vector3(lane,0,0))
	player.set_physics_process(false)
	var a: Vector3=sample.route[0];var c: Vector3=sample.route[-1];var shelf: Vector3=sample.shelf
	var specs=[
		["entrance",Vector3(game._world.road_center(83),0.85,83),shelf+Vector3.UP],
		["incoming",a+Vector3.UP*0.85,shelf+Vector3(0,0.7,0)],
		["turn",shelf+Vector3(-1.7,0.85,0),c+Vector3.UP],
		["support",Vector3(shelf.x-7,terrain.ground.height(shelf.x-7,94)+0.85,94),shelf+Vector3(0,-0.4,0)],
		["return",c+Vector3.UP*0.85,shelf+Vector3(0,0.4,0)]]
	for spec in specs:
		game._frame_target(spec[1],spec[2]);player.set_physics_process(false)
		game._weather.set_qa_weather_clock(110.0);game._weather._apply_weather()
		for i in 16:await process_frame
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			var frame:=root.get_texture().get_image()
			frame.save_png(out+"/"+spec[0]+".png")
		var eye: Camera3D=player.get_node("FirstPersonCamera")
		views.append({"name":spec[0],"camera":str(eye.global_transform),"fov":eye.fov,"weather":game._weather.get_state()})
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"candidate":candidate,"failures":failures,"movement":movement,"walk_frames":walk_frames,"views":views,"route":str(sample.route),"bearings":sample.bearings,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"physics":ProjectSettings.get_setting("physics/3d/physics_engine"),"raster":str(root.content_scale_size),"limits":"One isolated switchback only. Old route disabled in prototype; no full route, encounters or item tests. Fixed cameras/daylight/weather; shader TIME and particle phase not pixel locked. Baseline cameras match candidate, but some are not on the old walking surface."},"  "))
	print("R5A_SWITCHBACK_", "PASS" if failures.is_empty() else "FAIL", " ",failures)
	await game._quit_cleanly(0 if failures.is_empty() else 2)

func walk(target: Vector3) -> void:
	if not failures.is_empty():return
	var reached:=false
	Input.action_press("move_forward")
	for i in 900:
		var direction:=Vector2(target.x-player.position.x,target.z-player.position.z)
		if direction.length()<0.22:reached=true;break
		player.rotation.y=atan2(-direction.x,-direction.y)
		player._camera_pitch=-0.12
		await physics_frame
		if i%12==0:movement.append({"at":str(player.position),"target":str(target),"floor":player.is_on_floor()})
	Input.action_release("move_forward")
	if not reached:
		failures.append("Walk failed at "+str(player.position)+" toward "+str(target))
		for i in player.get_slide_collision_count():print("R5A_CONTACT ",player.get_slide_collision(i).get_collider()," normal=",player.get_slide_collision(i).get_normal())
