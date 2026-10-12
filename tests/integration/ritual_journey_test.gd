extends SceneTree
## Full ordinary-input road/descent/basin journey. No position assignment.
var game: Node3D
var player: ShorePlayer
var failed := false
var max_y := -1000.0
var samples: Array = []
const OUT := "res://artifacts/qa/refinement/"
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok: failed=true; push_error("RITUAL_JOURNEY_FAIL "+message)
func walk(at: Vector3) -> void:
	if failed: return
	Input.action_press("move_forward")
	var reached := false
	for frame in 2200:
		var direction := Vector2(at.x-player.position.x,at.z-player.position.z)
		if direction.length()<0.24: reached=true; break
		player.rotation.y=atan2(-direction.x,-direction.y)
		await physics_frame
	Input.action_release("move_forward")
	check(reached,"cannot walk to "+str(at)+" from "+str(player.position))
func capture(label: String,target: Vector3) -> void:
	var toward: Vector3 = target-player.get_node("FirstPersonCamera").global_position
	player.rotation.y=atan2(-toward.x,-toward.z)
	player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
	for i in 8: await physics_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+label+".png")
func run() -> void:
	DirAccess.make_dir_recursive_absolute(OUT)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	player=game.get_node("Player")
	var world := game.get_node("ShoreWorld")
	var abyss := world.get_node("Abyss") as ShoreAbyss
	var basin := world.get_node("Abyss/DescentRoute/RedTidalBasin")
	var ocean := world.get_node("Ocean") as ShoreOcean
	var ritual := game.get_node("ShoreRitual")
	for i in 30: await physics_frame
	for z in range(-27,139,4): await walk(Vector3(world.road_center(z),0,z))
	var route: PackedVector3Array=abyss._route.route_points
	await walk(route[0])
	for i in range(1,route.size(),4): await walk(route[i])
	await walk(route[-1])
	await capture("basin-arrival",ocean.signals.red.node.global_position)
	var end: Vector3=basin.approach[0]
	var tangent := (route[-1]-route[-2]).normalized()
	await walk(end+tangent*3.8)
	for i in range(1,basin.approach.size()-1): await walk(basin.approach[i])
	var binding: Node3D=ocean.signals.red.interaction
	var outward: Vector3=basin.approach[2]-binding.global_position
	outward.y=0; outward=outward.normalized()
	await walk(binding.global_position+outward*1.65)
	await capture("relic-binding",binding.global_position)
	for i in 10: await physics_frame
	Input.action_press("interact"); await physics_frame; await physics_frame
	Input.action_release("interact")
	check(ocean.signals.red.collected and basin.response_count==1,"reachable binding did not release")
	var start_y := player.position.y
	max_y=start_y
	var cancel_at := -1.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cancel-at="): cancel_at=float(arg.trim_prefix("--cancel-at="))
	var cancelled := false
	var greatest_rise := 0.0
	for frame in int((ShoreExperience.RITUAL_SECONDS+5.0)*60):
		await physics_frame
		if failed: break
		if frame%60==0:
			samples.append({"frame":frame,"phase":ritual.phase,"age":ritual.age,"y":player.position.y,"water":ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise,"underwater":player.underwater_depth})
		greatest_rise=maxf(greatest_rise,ShoreRedSeaState.rise)
		if ritual.age>8*ShoreExperience.RITUAL_TIME_SCALE and ritual.age<37*ShoreExperience.RITUAL_TIME_SCALE:
			max_y=maxf(max_y,player.position.y)
		if frame in [120,720,1380,2040,2580]:
			await capture("ritual-%04d"%frame,Vector3(0,20,196) if frame>700 else binding.global_position+Vector3.UP*15)
		if frame%180==0:
			Input.action_press("interact")
		elif frame%180==2: Input.action_release("interact")
		if cancel_at>=0 and not cancelled and ritual.age>=cancel_at:
			var key := InputEventKey.new(); key.physical_keycode=KEY_R; key.pressed=true
			Input.parse_input_event(key); cancelled=true
	check(basin.response_count==1,"duplicate release")
	check(player.position.distance_to(player._spawn_position)<2.0,"recovery did not return to spawn")
	check(ShoreRedSeaState.rise==0.0 and player.forced_upflow==0.0 and player.ritual_shake==0.0,"temporary state survived reset")
	if cancel_at<0:
		check(max_y>start_y+18.0 and greatest_rise>23.5,"flood did not visibly carry player")
		check(ritual.recovery_count==1 and world.get_node("LighthouseLandmark").persistent_red,"aftermath not completed once")
		for i in 1100: await physics_frame
		await capture("aftermath",Vector3(-1400,300,1200))
	else: check(ritual.recovery_count==0,"cancel completed ritual")
	var file := FileAccess.open(OUT+"ritual-journey"+("-cancel-"+str(cancel_at) if cancel_at>=0 else "")+".json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"max_player_lift":max_y-start_y,"max_water_rise":greatest_rise,"samples":samples},"  "))
	print("RITUAL_JOURNEY_","FAIL" if failed else "PASS"," lift=",max_y-start_y," flood=",greatest_rise)
	await game._quit_cleanly(2 if failed else 0)
