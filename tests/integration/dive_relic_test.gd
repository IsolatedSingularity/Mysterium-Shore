extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,why: String) -> void:
	if not ok:
		failed=true
		push_error("DIVE_RELIC_FAIL "+why)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	for i in 30: await physics_frame
	var start := player.position.y
	Input.action_press("swim")
	for i in 14: await physics_frame
	check(player.position.y>start+0.5,"Space did not jump on land")
	Input.action_release("swim")
	for i in 90: await physics_frame
	check(player.is_on_floor(),"jump did not land")
	player.position=Vector3(-60,-3.8,30)
	player.velocity=Vector3.ZERO
	for i in 300: await physics_frame
	check(player.underwater_depth>1.8 and player.is_swimming,"release did not dive into ocean")
	check(game.get_node("Ambience/ContextScore").desired=="ocean","deep ocean misclassified as stairs")
	Input.action_press("swim")
	for i in 200: await physics_frame
	check(player.underwater_depth<0.05,"holding Space did not resurface")
	Input.action_release("swim")
	var relic: Node3D=ocean.signals.red.node
	player.position=Vector3(25,ShoreRedSeaState.LEVEL-0.1,220)
	player.velocity=Vector3.ZERO
	for i in 300: await physics_frame
	check(player.is_in_red_water and player.underwater_depth>0.1,"red basin submersion failed")
	Input.action_press("swim")
	for i in 180: await physics_frame
	check(player.underwater_depth<0.05,"red basin cannot resurface")
	Input.action_release("swim")
	var binding: Node3D=ocean.signals.red.interaction
	player.position=binding.global_position+Vector3(0,0,-1.7)
	player.velocity=Vector3.ZERO
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	var offset := binding.global_position-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	for i in 5: await physics_frame
	Input.action_press("interact")
	for i in 3: await physics_frame
	Input.action_release("interact")
	check(ocean.signals.red.collected,"third relic unreachable with E: "+str(player.position))
	check(basin.response_count==1 and basin._response.playing,"collection did not trigger response")
	check(not ocean.collect_signal("red"),"duplicate relic pickup")
	basin.awaken()
	check(basin.response_count==1,"response replayed")
	Input.action_press("swim")
	for i in 200: await physics_frame
	check(player.underwater_depth<0.05,"red sea cannot resurface")
	Input.action_release("swim")
	game._debug_respawn()
	for i in 60: await physics_frame
	check(not player.is_in_water and player.underwater_depth==0.0,"reset retained underwater effect")
	check(ocean.signals.red.collected,"reset lost session pickup")
	check(not basin._response.playing and basin.response_age<0.0,"reset retained relic response")
	print("DIVE_RELIC_","FAIL" if failed else "PASS"," jump=landed ocean=dive-rise red=dive-pickup-rise response=once reset=retains-pickup")
	await game._quit_cleanly(2 if failed else 0)
