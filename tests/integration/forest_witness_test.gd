extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed=true
		push_error("WITNESS_FAIL "+message)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var witness := game.get_node("ShoreWorld/Props/ForestWitness")
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	player.set_physics_process(false)
	player.position=Vector3(game.get_node("ShoreWorld").road_center(97),0.84,97)
	player.rotation.y=PI
	eye.rotation.x=0
	for i in 240: await physics_frame
	check(witness.seen_seconds==0.0,"ordinary road gaze consumed hidden encounter")
	var hill_at: Vector3=witness.global_position+Vector3(-12,0,-12)
	hill_at.y=ShoreGeometry.coast_height(hill_at.x-game.get_node("ShoreWorld").road_center(hill_at.z),hill_at.z)+0.85
	player.position=hill_at
	var offset: Vector3=witness.global_position+Vector3.UP*7.0-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	eye.rotation.x=atan2(offset.y,Vector2(offset.x,offset.z).length())
	for i in 240: await physics_frame
	check(witness.seen_seconds>=3.5 and witness._figure.visible,"deliberate nearby gaze did not register")
	player.rotation.y+=PI
	for i in 5: await physics_frame
	check(witness.completed and not witness._figure.visible,"figure did not withdraw outside gaze")
	player.rotation.y-=PI
	for i in 30: await physics_frame
	check(not witness._figure.visible,"encounter repeated")
	print("WITNESS_","FAIL" if failed else "PASS"," road-gaze=ignored deliberate-look=registered departure=out-of-view once=true")
	await game._quit_cleanly(2 if failed else 0)
