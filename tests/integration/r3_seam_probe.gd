extends SceneTree
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	var route: PackedVector3Array=abyss._route.route_points
	var d := route[9]-route[7]
	player.position=route[8]-Vector3(-d.z,0,d.x).normalized()*1.65+Vector3.UP*0.8
	d=route[5]-route[3]
	var target := route[4]-Vector3(-d.z,0,d.x).normalized()*1.65
	Input.action_press("move_forward"); Input.action_press("sprint")
	for i in 240:
		var heading := Vector2(target.x-player.position.x,target.z-player.position.z)
		player.rotation.y=atan2(-heading.x,-heading.y)
		await physics_frame
	Input.action_release("move_forward"); Input.action_release("sprint")
	for i in player.get_slide_collision_count():
		var c := player.get_slide_collision(i)
		print("CONTACT ",c.get_collider().get_path()," at=",c.get_position()," normal=",c.get_normal())
		var contacted_shape := c.get_collider_shape() as CollisionShape3D
		if contacted_shape!=null and contacted_shape.shape is BoxShape3D:
			print("BOX transform=",contacted_shape.global_transform," size=",contacted_shape.shape.size," target_local=",contacted_shape.to_local(target))
		if c.get_collider().name=="RoadCollisionBed":
			var shape_node: CollisionShape3D=c.get_collider_shape()
			print("ROAD_END shape=",c.get_collider_shape()," position=",shape_node.position," yaw=",shape_node.rotation.y," shape=",shape_node.shape.get_class()," contact_local=",shape_node.to_local(c.get_position()))
		if c.get_collider().get_parent().name=="FracturedHeadlandVolume":
			var faces: PackedVector3Array=c.get_collider().get_parent().mesh.get_faces()
			for j in range(0,faces.size(),3):
				var hit: Variant=Geometry3D.segment_intersects_triangle(c.get_position()+c.get_normal()*0.05,c.get_position()-c.get_normal()*0.05,faces[j],faces[j+1],faces[j+2])
				var edge_distance := INF
				for k in 3: edge_distance=minf(edge_distance,c.get_position().distance_to(Geometry3D.get_closest_point_to_segment(c.get_position(),faces[j+k],faces[j+(k+1)%3])))
				if hit!=null or edge_distance<0.03: print("TRIANGLE ",j/3," vertices=",faces[j]," ",faces[j+1]," ",faces[j+2])
	print("ROUTE ",route.slice(0,10))
	await game._quit_cleanly(0)
