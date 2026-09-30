extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	for i in 90: await process_frame
	var fullscreen := DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	var camera := game.get_node("Player/FirstPersonCamera") as Camera3D
	var ok: bool = fullscreen and camera.current and game.get_node("ShoreWorld/Ocean").signals.size()==3
	await RenderingServer.frame_post_draw
	ok=ok and root.get_texture().get_image().save_png("res://artifacts/qa/second-bat-launch.png")==OK
	print("BAT_LAUNCH_", "PASS" if ok else "FAIL", " fullscreen=",fullscreen," window=",DisplayServer.window_get_size()," renderer=",RenderingServer.get_video_adapter_name())
	await game._quit_cleanly(0 if ok else 2)

