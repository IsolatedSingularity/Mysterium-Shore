extends SceneTree
var game: Node3D
var player: ShorePlayer
var failed := false
var OUT := "res://artifacts/r5a-review/representative-route/"
func _initialize() -> void: call_deferred("run")
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):OUT=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(OUT)
	game=(load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate(); root.add_child(game)
	player=game.get_node("Player")
	player._automated_input=true
	while not game.atmosphere_ready: await process_frame
	var world := game.get_node("ShoreWorld")
	for i in 30: await physics_frame
	await capture("roadfall",Vector3(world.road_center(-76),7,-76))
	# Start at the actual spawn. No teleport to the hill or encounter.
	for z in range(-27,63,4): await walk(Vector2(world.road_center(z),z))
	var trail := world.get_node("Terrain/HillMaintenanceSteps") as ShoreHillRoute
	print("TRAIL_ROUTE ",trail.route)
	if trail.route.size()<25 or trail.shelf.distance_to(Vector3(19.11672,7.63283,98))>0.01:fail("Previewed switchback is missing from production")
	if not is_equal_approx(player.get_node("FirstPersonCamera").fov,71.0):fail("Gameplay FOV changed unexpectedly")
	var buoy=world.get_node("Props/MaritimeBuoy")
	var boat=world.get_node("Ocean/MorrowMotorLaunch")
	if not buoy.scale.is_equal_approx(Vector3.ONE*3.0):fail("Buoy enlargement missing")
	if Vector2(buoy.position.x-boat.position.x,buoy.position.z-boat.position.z).length()<110:fail("Boat and buoy separation missing")
	var density: float=game._weather._fog_material.get_shader_parameter("density")
	if density<0.0192 or density>0.04506:fail("Fog density outside updated weather range")
	await capture("trail-entry",trail.route[1])
	for i in trail.route.size():
		var at := trail.route[i]
		await walk(Vector2(at.x,at.z))
		await capture("trail-"+str(i),trail.route[mini(i+1,trail.route.size()-1)]+Vector3.UP*1.3)
	var witness := world.get_node("Props/ForestWitness")
	await capture("hill-witness",witness.global_position+Vector3.UP*7)
	for i in 180: await physics_frame
	if witness.seen_seconds<2.5: fail("Witness not discovered from trail endpoint")
	# Turn away, witness should withdraw only after observation.
	player.rotation.y+=PI
	player._camera_pitch=0.0
	for i in 15: await physics_frame
	if not witness.completed: fail("Witness did not withdraw")
	for i in range(trail.route.size()-2,-1,-1):
		var at := trail.route[i]; await walk(Vector2(at.x,at.z))
	print("HILL_ROUTE_", "FAIL" if failed else "PASS", " spawn-to-lookout-and-back")
	await game._quit_cleanly(2 if failed else 0)
func walk(target: Vector2) -> void:
	if failed: return
	Input.action_press("move_forward")
	var reached := false
	for i in 1500:
		var direction := target-Vector2(player.position.x,player.position.z)
		if direction.length()<0.27: reached=true; break
		player.rotation.y=atan2(-direction.x,-direction.y)
		await physics_frame
	Input.action_release("move_forward")
	if not reached:
		for j in player.get_slide_collision_count(): print("CONTACT ",player.get_slide_collision(j).get_collider()," normal=",player.get_slide_collision(j).get_normal())
		fail("Cannot walk to "+str(target)+" stopped "+str(player.position))
func capture(label: String,target: Vector3) -> void:
	if failed: return
	game._frame_target(player.position,target)
	player._camera_pitch=player.get_node("FirstPersonCamera").rotation.x
	player.set_physics_process(true)
	for i in 8: await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+label+".png")
func fail(message: String) -> void:
	failed=true; push_error(message)
