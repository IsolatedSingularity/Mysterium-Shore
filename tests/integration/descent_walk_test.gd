extends SceneTree
const OUTPUT_DIR := "res://artifacts/qa/"
var game: Node3D
var player: CharacterBody3D
var failed := false
var floor_frames := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	player = game.get_node("Player")
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	player.position = Vector3(float(abyss._road_curve.call(136.0)),1.0,136.0)
	for i in 30: await physics_frame
	var route: PackedVector3Array = abyss._route.route_points.duplicate()
	var lane := 0.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--lane="): lane=float(arg.trim_prefix("--lane="))
	if lane != 0.0:
		for i in route.size():
			var before: Vector3 = abyss._route.route_points[maxi(0,i-1)]
			var after: Vector3 = abyss._route.route_points[mini(route.size()-1,i+1)]
			var side := Vector3(-(after-before).z,0,(after-before).x).normalized()
			route[i]+=side*lane
	await _walk(route[0])
	for i in range(1,route.size(),4):
		await _walk(route[i])
		if i%120 == 1:
			await _capture("descent-%03d"%i,Vector3(0,player.position.y-25,196))
	await _walk(route[-1])
	if player.position.y > -109: _fail("Did not reach deep landing")
	if lane == 0.0:
		var end := route[-1]
		var tangent := (route[-1]-route[-2]).normalized()
		var side := Vector3(-tangent.z,0,tangent.x).normalized()
		await _walk(end+tangent*3.8)
		await _walk(end+tangent*3.8+side*7.0)
		await _walk(end+tangent*3.8)
		await _walk(end)
	await _capture("descent-bottom-up",Vector3(0,0,196))
	for i in range(route.size()-1,0,-4):
		await _walk(route[i])
	await _walk(route[0])
	if player.position.y < -0.1: _fail("Did not return to road")
	print("DESCENT_WALK_%s floor_frames=%d depth=112m route=both-directions" % ["FAIL" if failed else "PASS",floor_frames])
	await game._quit_cleanly(2 if failed else 0)

func _walk(target: Vector3) -> void:
	if failed: return
	player.set_physics_process(true)
	Input.action_press("move_forward")
	var reached := false
	var airborne := 0
	for i in 500:
		var delta := Vector2(target.x-player.position.x,target.z-player.position.z)
		if delta.length()<0.24:
			reached = true
			break
		player.rotation.y = atan2(-delta.x,-delta.y)
		await physics_frame
		if player.is_on_floor():
			floor_frames += 1
			airborne = 0
		else: airborne += 1
		if airborne > 30 or absf(player.position.y-target.y)>5:
			_fail("Unsupported gallery at "+str(player.position)+" target "+str(target))
			break
	Input.action_release("move_forward")
	if not reached:
		for index in player.get_slide_collision_count():
			var hit := player.get_slide_collision(index)
			print("DESCENT_CONTACT ",hit.get_collider().get_path()," normal=",hit.get_normal())
		_fail("Cannot reach "+str(target)+" from "+str(player.position))

func _capture(label: String,target: Vector3) -> void:
	if failed or DisplayServer.get_name()=="headless": return
	game._frame_target(player.position,target)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT_DIR.path_join(label+".png"))

func _fail(message: String) -> void:
	failed = true
	push_error("DESCENT_WALK_FAIL "+message)
