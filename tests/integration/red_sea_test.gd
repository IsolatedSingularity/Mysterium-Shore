extends SceneTree
var game: Node3D
var player: ShorePlayer
var failed := false
func _initialize() -> void: call_deferred("_run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed = true
		push_error("RED_SEA_FAIL "+message)
func walk(target: Vector3, hold: bool = false) -> void:
	Input.action_press("move_forward")
	if hold: Input.action_press("swim")
	for i in 1000:
		var offset := target-player.position
		if Vector2(offset.x,offset.z).length()<0.25: break
		player.rotation.y=atan2(-offset.x,-offset.z)
		await physics_frame
	Input.action_release("move_forward")
	Input.action_release("swim")
	check(Vector2(target.x-player.position.x,target.z-player.position.z).length()<0.4,"could not reach "+str(target)+" from "+str(player.position))
func _run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	player=game.get_node("Player")
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	var end := abyss.route_point(1.0)
	var tangent := (abyss._route.route_points[-1]-abyss._route.route_points[-2]).normalized() as Vector3
	var side := Vector3(-tangent.z,0,tangent.x)
	player.position=end+Vector3.UP*0.84
	for i in 30: await physics_frame
	var basin := abyss.get_node("DescentRoute/RedTidalBasin")
	for i in range(1,6): await walk(basin.approach[i])
	await walk(basin.approach[5]+side*4.0)
	check(player.is_swimming and player.is_in_red_water,"submerged stair did not enter red water")
	for i in 30: await physics_frame
	Input.action_press("swim")
	# Wait for the actual surface crossing from the new deep bed, bounded by
	# depth / unchanged 2.6 m/s rise speed plus acceleration/settling time.
	var ascent_seconds := int(ceil(player.underwater_depth/2.6+2.0)*60.0)
	for i in ascent_seconds: await physics_frame
	check(player.underwater_depth<0.05,"held Space failed to resurface from deep bed")
	var start := player.position
	for i in 600:
		await physics_frame
		var water_y := ShoreRedSeaState.height(player.position,player._ocean._clock)
		var eye := player.get_node("FirstPersonCamera") as Camera3D
		check(eye.global_position.y-water_y>0.2 and eye.global_position.y-water_y<1.1,"red sea eye clearance")
	check(Vector2(player.position.x-start.x,player.position.z-start.z).length()<0.1,"ocean current leaked into red sea")
	# Swim to the foot of the same submerged stairs, then ascend and exit dry.
	for i in range(5,0,-1): await walk(basin.approach[i],true)
	await walk(end)
	check(player.is_on_floor() and not player.is_in_water,"cannot return to dry landing")
	# A fall into the chamber is caught by the red sea, without respawning.
	player.position=Vector3(0,-5,196)
	player.velocity=Vector3.ZERO
	for i in 600: await physics_frame
	check(player.position.y>ShoreRedSeaState.LEVEL-7.0,"water failed to dissipate fall velocity")
	check(player.is_in_red_water and not game._is_respawning,"chasm fall bypassed red sea")
	# Real physical-key event, including reset during the fallback fade.
	game._on_abyss_fall(player)
	for i in 6: await physics_frame
	var key := InputEventKey.new()
	key.physical_keycode=KEY_R
	key.pressed=true
	Input.parse_input_event(key)
	for i in 180: await physics_frame
	check(player.position.distance_to(player._spawn_position)<0.5,"R did not return to spawn")
	check(not player.is_in_water and not game._is_respawning and game._fade_rect.color.a==0.0,"R left stale water/fade state")
	check(player.is_physics_processing(),"R left controller disabled")
	# Hold forward against a solid blocker: stationary input is not a step.
	var blocker := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size=Vector3(4,3,0.2)
	collider.shape=box
	blocker.add_child(collider)
	game.add_child(blocker)
	blocker.position=player.position+Vector3(0,0,1.0)
	Input.action_press("move_forward")
	for i in 90: await physics_frame
	var phase := player._bob_phase
	for i in 180: await physics_frame
	Input.action_release("move_forward")
	check(absf(player._bob_phase-phase)<0.001,"stationary blocked input advanced walking bob/steps")
	print("RED_SEA_","FAIL" if failed else "PASS"," ramp=enter-return hold-space-surface=10s fall=caught reset=physical-R")
	await game._quit_cleanly(2 if failed else 0)
