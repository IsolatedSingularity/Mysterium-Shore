extends SceneTree
var failed := false
var checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	checks+=1
	if not ok: failed=true; push_error("AFTERMATH_FAIL "+label)
func run() -> void:
	seed(711)
	var game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	for i in 4: await physics_frame
	var tower: ShoreLighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	var ritual=game.get_node("ShoreRitual")
	var player=game.get_node("Player")
	check(not tower.aftermath_motion.active,"fresh session")
	game._on_abyss_fall(player)
	await create_timer(2.5).timeout
	check(not tower.aftermath_motion.active,"ordinary fall")
	check(not game._is_respawning and player.is_on_floor(),"fall recovery returned grounded control")
	for key in [false,true]:
		ritual._begin(); ritual._physics_process(4.0)
		game._debug_respawn(key)
		check(not tower.aftermath_motion.active and not ritual.completed,"precompletion cancellation")
	# Production completion and real recovery tween, not directly enabling state.
	ritual._begin(); ritual._physics_process(18.5)
	check(ritual.completed and tower.persistent_red,"completion semantics retained")
	check(not tower.aftermath_motion.active,"no opening during fade out")
	await create_timer(1.0).timeout
	check(not tower.aftermath_motion.active,"no opening while recovery remains obscured")
	await create_timer(1.5).timeout
	check(tower.aftermath_motion.active and tower.aftermath_motion.opening,"opening at visible recovery")
	check(game._fade_rect.color.a==0.0,"visible opening")
	var age: float=tower.aftermath_motion.age
	game._debug_respawn(false); game._debug_respawn(true)
	check(tower.aftermath_motion.age>=age,"R/P do not restart opening")
	check(ShoreRedSeaState.rise==0.0 and player.forced_upflow==0.0 and player.ritual_shake==0.0,"temporary ritual state cleared")
	print("LIFECYCLE_SMOKE_", "FAIL" if failed else "PASS", " checks=",checks)
	await game._quit_cleanly(2 if failed else 0)
