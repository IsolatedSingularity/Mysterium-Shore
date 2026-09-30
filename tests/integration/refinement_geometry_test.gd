extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok: failed=true; push_error("REFINEMENT_GEOMETRY_FAIL "+message)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var terrain := game.get_node("ShoreWorld/Terrain") as ShoreTerrain
	for i in 20: await physics_frame
	# The road behind spawn ends in the visible rock mesh, not a hidden box.
	check(terrain.get_node_or_null("SouthBoundaryBlocker")==null,"invisible road wall remains")
	player.rotation.y=0.0
	Input.action_press("move_forward"); Input.action_press("sprint")
	for frame in 900:
		if frame%35==0: Input.action_press("swim")
		if frame%35==2: Input.action_release("swim")
		await physics_frame
		check(player.position.z > -79.0,"jump spam escaped rear rockfall")
	Input.action_release("move_forward"); Input.action_release("sprint"); Input.action_release("swim")
	var query := PhysicsRayQueryParameters3D.create(Vector3(0,2,-65),Vector3(0,2,-90))
	query.exclude=[player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	check(not hit.is_empty(),"road end lacks visible collision")
	# The inland face is taller than a jump and has the same mesh/collider surface.
	for z in range(-60,130,10):
		var road := float(game.get_node("ShoreWorld").road_center(z))
		var y := terrain.ground.height(road+82,z)+2.0
		query=PhysicsRayQueryParameters3D.create(Vector3(road+75,y,z),Vector3(road+100,y,z))
		query.exclude=[player.get_rid()]
		hit=player.get_world_3d().direct_space_state.intersect_ray(query)
		check(not hit.is_empty(),"open backdrop boundary at z="+str(z))
	# Isolated offshore containment probe complements the actual spawn walk.
	player.position=Vector3(-108,-3.8,-58); player.velocity=Vector3.ZERO
	player.rotation.y=0.0
	Input.action_press("move_forward"); Input.action_press("swim")
	for frame in 600:
		await physics_frame
		check(player.position.z>-76.0,"swimmer bypassed rear storm boundary")
	Input.action_release("move_forward"); Input.action_release("swim")
	# Adding the rear flow must preserve the existing far-north containment.
	player.position=Vector3(-140,-3.8,375); player.velocity=Vector3.ZERO
	player.rotation.y=PI
	Input.action_press("move_forward"); Input.action_press("swim")
	for frame in 300:
		await physics_frame
		check(player.position.z<385.0,"north return current was lost")
	Input.action_release("move_forward"); Input.action_release("swim")
	var count := 0; var worst := -100.0
	if DisplayServer.get_name()!="headless":
		for batch in game.get_node("ShoreWorld/Props").get_children():
			if not batch is MultiMeshInstance3D or not "Pine" in str(batch.name): continue
			for i in batch.multimesh.instance_count:
				var at: Vector3=batch.to_global(batch.multimesh.get_instance_transform(i).origin)
				var root_gap := at.y-terrain.ground.height(at.x,at.z)
				worst=maxf(worst,root_gap); count+=1
				check(root_gap<0.05 and root_gap>-0.4,"unseated root "+str(at))
	print("REFINEMENT_GEOMETRY_","FAIL" if failed else "PASS"," roots=",count," largest_gap=",worst," rear=jump-spam inland=19-rays")
	await game._quit_cleanly(2 if failed else 0)
