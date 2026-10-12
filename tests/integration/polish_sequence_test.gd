extends SceneTree
var game: Node3D
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,why: String) -> void:
	if not ok:
		failed=true
		push_error("POLISH_SEQUENCE_FAIL "+why)
func run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	var ritual := game.get_node("ShoreRitual")
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var lighthouse := game.get_node("ShoreWorld/LighthouseLandmark")
	game._qa_daylight=0.12
	for i in 301:
		var at := abyss.route_point(float(i)/300.0)+Vector3.UP*0.85
		check(not ocean.contains_water(at),"dry gallery classified as ocean at "+str(at))
	# Verify the actual controller, not only the region helper.
	for t in [0.40,0.55,0.70]:
		player.position=abyss.route_point(t)+Vector3.UP*0.85
		player.velocity=Vector3.ZERO
		for i in 5: await physics_frame
		check(not player.is_swimming and player.underwater_depth==0.0,"dry gallery invokes swimming")
	var relic: Node3D=ocean.signals.red.node
	var binding: Node3D=ocean.signals.red.interaction
	player.position=binding.global_position+Vector3(0,0.05,-2.0)
	player.velocity=Vector3.ZERO
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	var toward := binding.global_position-eye.global_position
	player.rotation.y=atan2(-toward.x,-toward.z)
	player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
	for i in 4: await physics_frame
	Input.action_press("interact")
	for i in 2: await physics_frame
	Input.action_release("interact")
	check(ocean.signals.red.collected and basin.response_count==1,"release interaction did not start climax")
	check(relic.visible,"monument disappeared into inventory")
	basin.awaken()
	check(basin.response_count==1,"duplicate response")
	var starting_y := player.position.y
	var greatest_rise := 0.0
	var maximum_shake := 0.0
	var lift_checked := false
	var cancel := "--cancel" in OS.get_cmdline_user_args()
	for frame in int((ShoreExperience.RITUAL_SECONDS+5)*60):
		await physics_frame
		if "--look-up" in OS.get_cmdline_user_args() and frame>=420 and frame<1500:
			var look := Vector3(0,50,196)-eye.global_position
			player.rotation.y=atan2(-look.x,-look.z)
			player._camera_pitch=atan2(look.y,Vector2(look.x,look.z).length())
		greatest_rise=maxf(greatest_rise,ShoreRedSeaState.rise)
		maximum_shake=maxf(maximum_shake,player.ritual_shake)
		if frame in [90,480,960,1380]:
			print("CLIMAX_STAGE frame=",frame," age=",ritual.age," phase=",ritual.phase," sea=",ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise," player_y=",player.position.y," shake=",player.ritual_shake)
			if DisplayServer.get_name()!="headless":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("res://artifacts/qa/polish/climax-%04d.png"%frame)
		if cancel and frame==600:
			var key := InputEventKey.new()
			key.physical_keycode=KEY_R; key.pressed=true
			Input.parse_input_event(key)
		if cancel and frame==620: break
		if ritual.age>=ShoreExperience.WATER_RISE_END_SECONDS and not cancel and not lift_checked:
			check(player.position.y>starting_y+5.0,"water failed to carry the player upward")
			lift_checked=true
	check(ritual.age<0.0 and ShoreRedSeaState.rise==0.0,"water/reset remained active")
	check(not basin._response.playing and player.ritual_shake==0.0,"audio/shake remained active")
	check(player.position.distance_to(player._spawn_position)<2.0,"did not return to spawn")
	check(ocean.signals.red.collected,"session pickup lost")
	if not cancel:
		check(lift_checked,"active-rise lift assertion was not exercised")
		check(ritual.recovery_count==1 and lighthouse.persistent_red,"climax did not leave red aftermath exactly once")
		check(greatest_rise>23.5 and maximum_shake>0.8,"climax escalation missing")
	else: check(ritual.recovery_count==0,"cancel incorrectly completed ritual")
	print("POLISH_SEQUENCE_","FAIL" if failed else "PASS"," cancel=",cancel," max_rise=",greatest_rise," max_shake=",maximum_shake)
	await game._quit_cleanly(2 if failed else 0)
