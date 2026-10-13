extends SceneTree
## Independent dense support rays across the last road span and entry join.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var world := game.get_node("ShoreWorld")
	var player := game.get_node("Player") as ShorePlayer
	for i in 3: await physics_frame
	var failures := []
	var count := 0
	var lowest := 10.0
	for zi in 61:
		var z := 136.0+float(zi)*0.1
		for xi in 85:
			var x: float=world.road_center(z)-4.2+float(xi)*0.1
			var query := PhysicsRayQueryParameters3D.create(Vector3(x,0.2,z),Vector3(x,-1.5,z),0xFFFFFFFF,[player.get_rid()])
			var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
			count+=1
			if hit.is_empty():
				failures.append("unsupported "+str(Vector2(x,z)))
				for offset in [Vector3(0.001,0,0),Vector3(-0.001,0,0),Vector3(0,0,0.001),Vector3(0,0,-0.001)]:
					query.from=Vector3(x,0.2,z)+offset; query.to=Vector3(x,-1.5,z)+offset
					print("SUPPORT_NEIGHBOR ",offset," ",game.get_world_3d().direct_space_state.intersect_ray(query))
			else:
				lowest=minf(lowest,hit.position.y)
				if hit.normal.y<0.6: failures.append("steep floor "+str(hit.position))
	var f := FileAccess.open(OS.get_environment("SHORE_R3_RESULT"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":failures.is_empty(),"failures":failures,"rays":count,"minimum_floor_y":lowest,"scope":"Full road width +/-4.2m, z136..142 at 0.1m spacing; no collider layer changes."},"  "));f.close()
	print("SEAM_SUPPORT_","PASS" if failures.is_empty() else "FAIL"," rays=",count," failures=",failures.size())
	await game._quit_cleanly(0 if failures.is_empty() else 2)
