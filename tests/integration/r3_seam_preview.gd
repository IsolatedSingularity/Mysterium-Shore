extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var out := OS.get_environment("SHORE_SEAM_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	var player := game.get_node("Player") as ShorePlayer
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	var route: PackedVector3Array=abyss._route.route_points
	var headland: MeshInstance3D=abyss.get_node("FracturedHeadlandVolume")
	var faces := headland.mesh.get_faces()
	var vectors := []
	for v in faces: vectors.append([v.x,v.y,v.z])
	var f := FileAccess.open(out+"/headland.json",FileAccess.WRITE); f.store_string(JSON.stringify(vectors)); f.close()
	var collision: ConcavePolygonShape3D=headland.get_child(0).get_child(0).shape
	if collision.get_faces()!=faces: push_error("Visible/collision mismatch"); await game._quit_cleanly(2); return
	for mesh_name in ["ExcavatedThroat","ExcavatedFacing"]:
		var mesh_node: MeshInstance3D=abyss.get_node(mesh_name)
		var mesh_faces := mesh_node.mesh.get_faces()
		var mesh_vectors := []
		for v in mesh_faces: mesh_vectors.append([v.x,v.y,v.z])
		f=FileAccess.open(out+"/"+mesh_name+".json",FileAccess.WRITE); f.store_string(JSON.stringify(mesh_vectors)); f.close()
		if mesh_name=="ExcavatedThroat" and mesh_node.get_child(0).get_child(0).shape.get_faces()!=mesh_faces:
			push_error("Throat collision mismatch"); await game._quit_cleanly(2); return
	var invariant_meshes := {}
	for mesh_path in ["DescentRoute/ContinuousGallery","DescentRoute/RailsGratingsAndCables","DescentRoute/GallerySupport","DescentRoute/ConcreteCollars","DescentRoute/RedTidalBasin/RedWater","DescentRoute/RedTidalBasin/DrownedMaintenanceStairs/SubmergedStairSupport"]:
		var mesh_faces: PackedVector3Array=abyss.get_node(mesh_path).mesh.get_faces()
		if mesh_path.ends_with("RailsGratingsAndCables"):
			var rail_vectors := []
			for v in mesh_faces: rail_vectors.append([v.x,v.y,v.z])
			f=FileAccess.open(out+"/rails.json",FileAccess.WRITE); f.store_string(JSON.stringify(rail_vectors)); f.close()
		var context := HashingContext.new(); context.start(HashingContext.HASH_SHA256); context.update(var_to_bytes(mesh_faces))
		invariant_meshes[mesh_path]=context.finish().hex_encode()
	var guards := []
	for node in abyss._route.get_children():
		if node is StaticBody3D: guards.append({"transform":str(node.transform),"size":str(node.get_child(0).shape.size)})
	var road := game.get_node("ShoreWorld/Terrain/RoadCollisionBed")
	var road_shapes := []
	for node in road.get_children():
		road_shapes.append({"transform":str(node.transform),"class":node.shape.get_class(),"geometry":str(node.shape.size) if node.shape is BoxShape3D else str(node.shape.points)})
	f=FileAccess.open(out+"/invariants.json",FileAccess.WRITE); f.store_string(JSON.stringify({"meshes":invariant_meshes,"guards":guards,"road":road_shapes},"  ")); f.close()
	if DisplayServer.get_name()=="headless": await game._quit_cleanly(0); return
	var views := [["down",Vector3(-5,0.82,140),Vector3(-2,-0.5,145)],["left-return",Vector3(-3.04443,0.552035,142.4472),Vector3(-4,1.1,138)],["right-return",Vector3(-6.0,0.82,142.2),Vector3(-5,1.4,138)],["nearby",route[100]+Vector3.UP*0.8,route[106]]]
	var metadata := []
	player.set_physics_process(false)
	for view in views:
		player.position=view[1]
		var toward: Vector3=view[2]-player.get_node("FirstPersonCamera").global_position
		player.rotation.y=atan2(-toward.x,-toward.z); player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
		player.get_node("FirstPersonCamera").rotation.x=player._camera_pitch
		for i in 30: await physics_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+view[0]+".png")
		metadata.append({"view":view[0],"camera":str(player.get_node("FirstPersonCamera").global_transform),"fov":player.get_node("FirstPersonCamera").fov})
	player.set_physics_process(true)
	var d := route[9]-route[7]
	player.position=route[8]-Vector3(-d.z,0,d.x).normalized()*1.65+Vector3.UP*0.8; player.velocity=Vector3.ZERO
	d=route[5]-route[3]
	var target := route[4]-Vector3(-d.z,0,d.x).normalized()*1.65
	Input.action_press("move_forward"); Input.action_press("sprint")
	var reached := false
	for i in 240:
		var direction := Vector2(target.x-player.position.x,target.z-player.position.z)
		if direction.length()<0.24: reached=true; target=route[0]
		player.rotation.y=atan2(-direction.x,-direction.y)
		await physics_frame
		if i%4==0:
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out+"/frame-%03d.png"%(i/4))
	Input.action_release("move_forward"); Input.action_release("sprint")
	f=FileAccess.open(out+"/views.json",FileAccess.WRITE); f.store_string(JSON.stringify({"views":metadata,"local_snag_target_reached":reached,"motion_end":str(player.position),"policy":"Fixed normal-eye-height views, identical cameras/state; physics disabled only for comparison stills. Separate staged local walking motion uses active physics/input, not full-route proof."},"  ")); f.close()
	await game._quit_cleanly(0)
