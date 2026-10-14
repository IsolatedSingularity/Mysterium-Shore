extends SceneTree
## Temporary collision only for checking new visual geometry against body lanes.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	var installation=game.get_node("ShoreWorld/Abyss/IndustrialInstallation")
	var meshes=installation.find_children("*","MeshInstance3D",true,false)
	for mesh in meshes:
		var body := StaticBody3D.new(); body.collision_layer=1<<19; body.collision_mask=0
		var shape := CollisionShape3D.new(); shape.shape=mesh.mesh.create_trimesh_shape()
		body.add_child(shape); mesh.add_child(body)
	for i in 3: await physics_frame
	var query := PhysicsShapeQueryParameters3D.new()
	var capsule := CapsuleShape3D.new(); capsule.radius=0.38; capsule.height=1.7
	query.shape=capsule; query.collision_mask=1<<19; query.margin=0.08
	var points: PackedVector3Array=game.get_node("ShoreWorld/Abyss/DescentRoute").route_points
	var failures := []
	for i in range(1,points.size()-1,2):
		var delta := points[i+1]-points[i-1]; var side := Vector3(-delta.z,0,delta.x).normalized()
		for lane in [-1.65,0.0,1.65]:
			query.transform=Transform3D(Basis.IDENTITY,points[i]+side*lane+Vector3.UP*0.9)
			var hits=game.get_world_3d().direct_space_state.intersect_shape(query)
			for hit in hits: failures.append({"sample":i,"lane":lane,"assembly":str(hit.collider.get_parent().get_parent().name),"at":str(query.transform.origin)})
	var file := FileAccess.open(OS.get_environment("SHORE_CLEARANCE_OUT"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"pass":failures.is_empty(),"samples":960,"failures":failures},"  "))
	print("INDUSTRIAL_CLEARANCE ",failures.size()," conflicts")
	await game._quit_cleanly(0 if failures.is_empty() else 2)
