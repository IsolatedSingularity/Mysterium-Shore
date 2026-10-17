extends SceneTree
## Measures the original complete route against actual terrain triangles/rays.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	seed(711)
	var game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 30: await physics_frame
	var terrain: ShoreTerrain=game.get_node("ShoreWorld/Terrain")
	var trail: ShoreHillRoute=terrain.get_node("HillMaintenanceSteps")
	var flights=[]
	for j in trail.route.size()-1:
		var a: Vector3=trail.route[j]; var b: Vector3=trail.route[j+1]
		var direction:=Vector3(b.x-a.x,0,b.z-a.z).normalized()
		var side:=direction.cross(Vector3.UP)
		var length:=Vector2(b.x-a.x,b.z-a.z).length()
		var samples=[]
		for k in 81:
			var t:=k/80.0
			var center:=a.lerp(b,t)
			var deck:=lerpf(a.y,b.y,clampf((t*length-2.0)/(length-4.0),0,1))
			for lane in [-1.35,0.0,1.35]:
				var at: Vector3=center+side*lane
				var ground:=terrain.ground.height(at.x,at.z)
				var query:=PhysicsRayQueryParameters3D.create(Vector3(at.x,ground+0.03,at.z),Vector3(at.x,ground-0.1,at.z))
				var hit:=terrain.get_world_3d().direct_space_state.intersect_ray(query)
				samples.append({"t":t,"lane":lane,"x":at.x,"z":at.z,"ground":ground,"deck":deck,"clearance":deck-ground,"ray_y":hit.position.y if not hit.is_empty() else null})
		flights.append({"index":j,"a":[a.x,a.y,a.z],"b":[b.x,b.y,b.z],"length":length,"samples":samples})
	var grid=[]
	for z in range(58,114):
		for offset in range(5,62):
			var x: float=game._world.road_center(z)+offset
			grid.append([x,z,terrain.ground.height(x,z),offset])
	FileAccess.open("res://artifacts/r5a/survey.json",FileAccess.WRITE).store_string(JSON.stringify({"flights":flights,"grid":grid,"engine":Engine.get_version_info(),"physics":ProjectSettings.get_setting("physics/3d/physics_engine")},"  "))
	print("R5A_SURVEY_DONE flights=",flights.size()," grid=",grid.size())
	await game._quit_cleanly(0)
