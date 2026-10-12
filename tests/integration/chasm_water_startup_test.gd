extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	if not ok: failed=true; push_error("R2_STARTUP_FAIL "+message)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var ritual := game.get_node("ShoreRitual")
	for i in 30: await physics_frame
	check(player.is_on_floor(),"spawn not playable")
	# Immediate flotation and underwater state, not the deferred full route test.
	player.position=Vector3(30,-114.8,220); player.velocity=Vector3.ZERO
	Input.action_press("swim")
	for i in 150: await physics_frame
	check(player.is_in_red_water and player.is_swimming,"ordinary held swim did not float")
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	var clearance := eye.global_position.y-ShoreRedSeaState.height(player.position,ocean._clock)
	check(clearance>0.2 and clearance<1.1,"CPU wave clearance")
	Input.action_release("swim")
	for i in 150: await physics_frame
	check(player.underwater_depth>0.1,"released swim did not enter underwater state")
	# Production interaction at its reachable binding, without a long approach.
	var binding: Node3D=ocean.signals.red.interaction
	player.position=binding.global_position+Vector3(0,-0.64,-1.7)
	player.velocity=Vector3.ZERO
	for i in 30: await physics_frame
	var offset := binding.global_position-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	for i in 2: await physics_frame
	Input.action_press("interact")
	for i in 2: await physics_frame
	Input.action_release("interact")
	for i in 270: await physics_frame
	check(ocean.signals.red.collected and basin.response_count==1 and ritual.age>4.0,"ritual input/startup did not reach flood")
	check(ShoreRedSeaState.rise>0 and player.forced_upflow>0 and player.forced_upflow<=6.2,"flood owner/carrier inactive or unbounded")
	print("R2_STARTUP_","FAIL" if failed else "PASS"," float_clearance=",clearance," ritual_age=",ritual.age," rise=",ShoreRedSeaState.rise)
	await game._quit_cleanly(2 if failed else 0)
