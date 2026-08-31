extends SceneTree

## Regression coverage for the generated road: every sampled span must settle
## on the continuous collision bed, and no full-width prop may remain in the
## walkable route.

func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("main scene did not load")
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in 60:
		await process_frame
	var player := game.find_child("Player", true, false) as CharacterBody3D
	var world := game.find_child("ShoreWorld", true, false) as Node3D
	if player == null or world == null:
		_fail("runtime player/world missing")
		return
	if world.find_child("AbyssTerminalBarrier", true, false) != null or world.find_child("AbyssTerminalConeLeft", true, false) != null or world.find_child("AbyssTerminalConeRight", true, false) != null:
		_fail("terminal road blocker is still present")
	if world.find_child("RoadRitualGateCollider", true, false) != null or world.find_child("RoadEntryGateCollider", true, false) != null:
		_fail("decorative road frame still has a blocking collider")

	var samples := [-68.0, -52.0, -31.0, -8.0, 18.0, 44.0, 72.0, 101.0, 126.0, 138.0]
	for z in samples:
		player.set_physics_process(false)
		player.velocity = Vector3.ZERO
		player.global_position = Vector3(world.road_center(float(z)), 2.2, float(z))
		player.set_physics_process(true)
		for _frame in 30:
			await physics_frame
		player.set_physics_process(false)
		var settled_y := player.global_position.y
		if not player.is_on_floor() or settled_y < 0.68 or settled_y > 1.12:
			_fail("road floor regression at z=%.1f y=%.3f on_floor=%s" % [float(z), settled_y, str(player.is_on_floor())])
			return

	# A controlled forward sweep confirms the open route is traversable rather
	# than merely teleport-safe. It follows the generated centerline from the
	# south approach to just before the lip without relying on keyboard input.
	player.set_physics_process(false)
	player.global_position = Vector3(world.road_center(-68.0), 0.82, -68.0)
	player.velocity = Vector3.ZERO
	var previous_z := player.global_position.z
	for _step in 400:
		var target_z := player.global_position.z + 0.50
		var tangent := Vector3(world.road_center(target_z) - world.road_center(player.global_position.z), 0.0, target_z - player.global_position.z).normalized()
		player.velocity = tangent * 30.0
		player.move_and_slide()
		await physics_frame
		if player.global_position.z <= previous_z + 0.05 or player.global_position.y < 0.68:
			_fail("forward route sweep stalled at z=%.2f y=%.3f" % [player.global_position.z, player.global_position.y])
			return
		previous_z = player.global_position.z
		if previous_z >= 130.0:
			break
	if previous_z < 128.0:
		_fail("forward route sweep did not reach the open lip")
		return

	print("COLLISION_SEQUENCE_PASS samples=%d traversal_end=%.1f road_bed=continuous blocker=removed" % [samples.size(), previous_z])
	for node in game.find_children("*", "AudioStreamPlayer", true, false):
		var audio := node as AudioStreamPlayer
		audio.stop()
		audio.stream = null
	for node in game.find_children("*", "AudioStreamPlayer3D", true, false):
		var spatial_audio := node as AudioStreamPlayer3D
		spatial_audio.stop()
		spatial_audio.stream = null
	game.queue_free()
	for _frame in 30:
		await process_frame
	ShoreResourceCatalog.clear_for_tests()
	quit(0)


func _fail(message: String) -> void:
	push_error("COLLISION_SEQUENCE_FAIL " + message)
	quit(2)
