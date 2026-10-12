extends SceneTree
## Native focused input test at current ritual states, separate from route proof.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ritual := game.get_node("ShoreRitual")
	for i in 4: await process_frame
	root.grab_focus()
	await create_timer(0.3).timeout
	var passed := root.has_focus()
	player._automated_input=false
	player._capture_mouse()
	passed=passed and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED
	ritual.set_physics_process(false)
	ritual._begin()
	var samples := []
	for age in [0.5,3.5,10.0,17.5]:
		ritual._physics_process(age-ritual.age)
		var before := Vector2(player.rotation.y,player._camera_pitch)
		var motion := InputEventMouseMotion.new(); motion.relative=Vector2(13,-7)
		# OS mouse coordinates are transformed into viewport coordinates by input dispatch.
		var inverse := root.get_final_transform().affine_inverse()
		var viewport_motion := inverse.basis_xform(motion.relative)
		Input.parse_input_event(motion)
		await process_frame
		var change := Vector2(angle_difference(before.x,player.rotation.y),player._camera_pitch-before.y)
		var expected := -viewport_motion*ShorePlayer.MOUSE_SENSITIVITY
		var ok := change.distance_to(expected)<0.00001 and player.is_physics_processing()
		passed=passed and ok
		samples.append({"age":age,"delta":str(change),"expected":str(expected),"viewport_transform":str(root.get_final_transform()),"passed":ok})
	player._release_mouse(); player._automated_input=true
	game._debug_respawn()
	var f := FileAccess.open(OS.get_environment("SHORE_R2_RESULT"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":passed,"samples":samples,"mouse_released":Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"policy":"Actual parse_input_event and native focused captured-input path; staged ritual ages, not journey evidence."},"  ")); f.close()
	print("R2_FREE_LOOK_","PASS" if passed else "FAIL")
	await game._quit_cleanly(0 if passed else 2)
