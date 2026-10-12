extends SceneTree
## Short contact/prompt diagnostic, same held-swim setup as the unchanged smoke.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	var exploration := game.get_node("ShoreExploration")
	for i in 30: await physics_frame
	player.position=Vector3(30,-114.8,220); player.velocity=Vector3.ZERO
	Input.action_press("swim")
	var samples := []
	for i in 150:
		await physics_frame
		if i%15==14:
			samples.append({"tick":i+1,"clearance":eye.global_position.y-ShoreRedSeaState.height(player.position,ocean._clock),"position":str(player.position),"vy":player.velocity.y,"ceiling":player.is_on_ceiling()})
	Input.action_release("swim")
	game._debug_respawn()
	player.position=Vector3(30,-116.8,220); player.velocity=Vector3.ZERO
	game.get_node("ShoreRitual")._begin()
	var blocked_hints := 0
	for i in 601:
		await physics_frame
		if player.is_on_ceiling() and exploration._prompt.text=="Blocked above. Swim clear.": blocked_hints+=1
	var result := {"float_samples":samples,"blocked_hint_frames":blocked_hints,"passed":blocked_hints>30}
	var file := FileAccess.open(OS.get_environment("SHORE_R2_RESULT"),FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  ")); file.close()
	print("R2_CONTACT_PROBE ",JSON.stringify(result))
	await game._quit_cleanly(0 if result.passed else 2)
