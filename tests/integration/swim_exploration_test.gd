extends SceneTree

var game: Node3D
var player: ShorePlayer
var ocean: ShoreOcean
var exploration: Node
var failed := false
var swim_frames := 0
var max_camera_water_gap := -100.0
var min_camera_water_gap := 100.0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool,message: String) -> void:
	if not condition:
		failed=true
		push_error("SWIM_FAIL "+message)

func _run() -> void:
	game=(load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate()
	root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player")
	ocean=game.get_node("ShoreWorld/Ocean")
	exploration=game.get_node("ShoreExploration")
	var world := game.get_node("ShoreWorld")
	player.position=Vector3(world.road_center(28.0),1.0,28)
	for i in 30: await physics_frame
	# E at the road must not pick up a distant signal.
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	check(exploration._collected.is_empty(),"remote pickup accepted")
	await walk_to(Vector2(-25.5,28))
	await take("green")
	check(float(ocean._water_material.get_shader_parameter("lure_active"))==0.0,"collected green glow remains on sea")
	var before := ocean._boat.transform
	Input.action_press("swim")
	await walk_to(Vector2(ocean._boat.position.x+2.4,ocean._boat.position.z-1.0))
	Input.action_release("swim")
	check(player.is_swimming,"boat cannot be reached by swimming")
	check(before.origin.distance_to(ocean._boat.position)>0.01,"boat did not follow waves")
	check(absf(ocean._boat.rotation.x)<0.35 and absf(ocean._boat.rotation.z)<0.35,"boat tilt is excessive")
	await take("amber")
	check(exploration._collected.size()==2,"two distinct signals were not acquired")
	check(game.get_node("Ambience/ContextScore").desired=="ocean","ocean score context was not selected")
	check(game.get_node("Ambience/ContextScore").voice.volume_db<=-2.99,"ocean score exceeds its gain cap")
	check(not ocean.collect_signal("amber"),"duplicate collection accepted")
	# Swim back to the same access, then climb onto the road without teleporting.
	Input.action_press("swim")
	await walk_to(Vector2(-26,28))
	Input.action_release("swim")
	await walk_to(Vector2(world.road_center(28.0),28))
	for i in 30: await physics_frame
	check(player.is_on_floor() and not player.is_in_water,"return to dry land failed")
	for i in 90: await physics_frame
	check(game.get_node("Ambience/ContextScore").desired=="","ocean context did not clear on exit")
	check(swim_frames>120 and min_camera_water_gap>0.20 and max_camera_water_gap<1.1,"swimming camera clips water or floats too high")
	# A gradual current prevents reaching the finite sea's hidden outer edge.
	player.position=Vector3(-140,-3.7,40)
	player.rotation.y=PI*0.5
	Input.action_press("move_forward")
	Input.action_press("swim")
	for i in 180: await physics_frame
	Input.action_release("move_forward")
	Input.action_release("swim")
	check(player.position.x>-145.0 and player.is_swimming,"swimmer can escape the bounded ocean")
	# A gallery below sea level is not swimming water.
	player.position=Vector3(0,-80,196)
	for i in 3: await physics_frame
	check(not player.is_in_water,"chasm incorrectly treated as ocean")
	await after_swim_checks()
	print("SWIM_%s swim_frames=%d camera_gap=%.2f..%.2f signals=%d exit=dry"%["FAIL" if failed else "PASS",swim_frames,min_camera_water_gap,max_camera_water_gap,exploration._collected.size()])
	await game._quit_cleanly(2 if failed else 0)

func after_swim_checks() -> void:
	pass

func walk_to(target: Vector2) -> void:
	if failed: return
	player.set_physics_process(true)
	Input.action_press("move_forward")
	Input.action_press("swim")
	var reached := false
	for i in 1400:
		var offset := target-Vector2(player.position.x,player.position.z)
		if offset.length()<0.25:
			reached=true
			break
		player.rotation.y=atan2(-offset.x,-offset.y)
		await physics_frame
		if player.is_swimming:
			swim_frames+=1
			var eye := player.get_node("FirstPersonCamera") as Camera3D
			var gap := eye.global_position.y-ocean.surface_height(player.position)
			min_camera_water_gap=minf(min_camera_water_gap,gap)
			max_camera_water_gap=maxf(max_camera_water_gap,gap)
	Input.action_release("move_forward")
	check(reached,"cannot reach "+str(target)+" from "+str(player.position))

func take(id: String) -> void:
	if failed: return
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	var at := (ocean.signals[id].node as Node3D).global_position
	var offset := at-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	eye.rotation.x=player._camera_pitch
	for i in 3: await physics_frame
	check(exploration._target==id,"nearby signal has no pickup prompt: "+id)
	Input.action_press("interact")
	for i in 2: await physics_frame
	Input.action_release("interact")
	check(ocean.signals[id].collected,"E did not collect "+id)
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://artifacts/qa/".path_join("pickup-"+id+".png"))
