extends SceneTree
const OUTPUT_DIR := "res://artifacts/qa/"
var _failed := false
var _game: Node3D
var _player: CharacterBody3D
var _world: Node3D
var _floor_frames := 0

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	_game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(_game)
	_world = _game.get_node("ShoreWorld")
	_player = _game.get_node("Player")
	_player.position = Vector3(_world.road_center(28.0),1.1,28)
	for _i in 30:
		await physics_frame
	# Real InputMap/controller movement both ways through the guardrail opening.
	await _walk(Vector2(-24.0,28.0))
	await _capture("shore-lure",Vector3(-26,-3.7,28))
	await _walk(Vector2(_world.road_center(28.0),28.0))
	# Follow the road in small waypoints, turn around at the lip and retreat.
	for z in range(32,140,4):
		await _walk(Vector2(_world.road_center(float(z)),float(z)))
	await _capture("lip-forward",Vector3(0,-40,330))
	await _capture("lip-coast",Vector3(-160,-12,135))
	await _capture("lip-inland",Vector3(65,28,135))
	for z in range(132,76,-4):
		await _walk(Vector2(_world.road_center(float(z)),float(z)))
	await _capture("retreat-forward",Vector3(0,-6,210))
	await _capture("retreat-coast",Vector3(-65,-3,110))
	await _capture("retreat-back",Vector3(_world.road_center(30.0),1,30))
	print("COASTAL_WALK_%s floor_frames=%d shore=out-and-back chasm=approach-and-retreat" % ["FAIL" if _failed else "PASS",_floor_frames])
	await _game._quit_cleanly(2 if _failed else 0)

func _walk(target: Vector2) -> void:
	if _failed:
		return
	_player.set_physics_process(true)
	Input.action_press("move_forward")
	var reached := false
	var airborne := 0
	for _step in 720:
		var delta_xz := target - Vector2(_player.position.x,_player.position.z)
		if delta_xz.length() < 0.30:
			reached = true
			break
		_player.rotation.y = atan2(-delta_xz.x,-delta_xz.y)
		await physics_frame
		if _player.is_on_floor():
			_floor_frames += 1
			airborne = 0
		else:
			airborne += 1
		if airborne > 35 or _player.position.y < -5.5:
			_failed = true
			push_error("COASTAL_WALK_FAIL unsupported route at " + str(_player.position))
			break
	Input.action_release("move_forward")
	if not reached:
		_failed = true
		push_error("COASTAL_WALK_FAIL cannot reach " + str(target) + " stopped " + str(_player.position))

func _capture(label: String, target: Vector3) -> void:
	if DisplayServer.get_name() == "headless":
		return
	_game._frame_target(_player.position,target)
	for _frame in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUTPUT_DIR.path_join("walk-"+label+".png"))
