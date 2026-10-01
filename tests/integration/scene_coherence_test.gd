extends SceneTree

const OUTPUT := "res://artifacts/qa/"
var game: Node3D
var failed := false

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool,message: String) -> void:
	if not condition:
		failed=true
		push_error("COHERENCE_FAIL "+message)

func _run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game._qa_daylight=0.12
	var player := game.get_node("Player") as ShorePlayer
	var weather := game.get_node("WeatherDirector") as ShoreWeatherDirector
	var world := game.get_node("ShoreWorld")
	var ocean := world.get_node("Ocean") as ShoreOcean
	var props := world.get_node("Props")
	var lighthouse := world.get_node("LighthouseLandmark") as ShoreLighthouse
	game.get_node("ChasmProgression").set_process(false)
	for i in 40: await physics_frame
	var impacts := weather._impacts.multimesh
	var strikes := weather._strikes.multimesh
	var active := 0
	for i in impacts.instance_count:
		var data := impacts.get_instance_custom_data(i)
		check(data==strikes.get_instance_custom_data(i),"rain and splash timestamps differ")
		check(impacts.get_instance_transform(i)==strikes.get_instance_transform(i),"rain and splash endpoints differ")
		if data.g>0: active+=1
	# Dummy rendering does not retain MultiMesh instance buffers for readback.
	if DisplayServer.get_name()!="headless":
		check(active>20,"no active colliding rain strikes")
	for lens in props._hazard_lenses:
		check(lens.get_parent().name in ["BreakdownSedan","AbandonedWagon"],"indicator detached from vehicle hierarchy")
	var wagon := props.get_node("AbandonedWagon") as MeshInstance3D
	check(wagon.get_node("DimHeadlight").position.z>0,"headlight is on wrong local end")
	for lens in props._hazard_lenses:
		var car := lens.get_parent() as MeshInstance3D
		check(car.mesh.get_aabb().grow(0.08).has_point(lens.position),"indicator extends beyond authored car bounds")
	check(ocean.get_node("ColdSea").mesh.get_aabb().size.length()<2000,"water expanded to landmark distance")
	var initial_bob := ocean._boat.position.y
	var bob_range := Vector2(initial_bob,initial_bob)
	for i in 180:
		await physics_frame
		bob_range.x=minf(bob_range.x,ocean._boat.position.y)
		bob_range.y=maxf(bob_range.y,ocean._boat.position.y)
		check(absf(ocean._boat.position.y-ocean.surface_height(ocean._boat.position))<0.10,"boat detaches from the water surface")
	check(bob_range.y-bob_range.x>0.12,"sea has no meaningful swell")
	await shot("coherence-road",Vector3(world.road_center(8.0),0.84,8),Vector3(world.road_center(20.0),0.6,20))
	await shot("coherence-fence",Vector3(world.road_center(18.0)-1,0.84,18),Vector3(-12,-0.7,28))
	await shot("coherence-shore",Vector3(-18,-1.2,28),Vector3(-28,-3.6,28))
	await shot("coherence-boat-near",Vector3(-70.8,-3.50,52),Vector3(-74,-3.25,54))
	await shot("coherence-boat-deck",Vector3(-72,-1.8,50),Vector3(-74,-3.5,54))
	await shot("coherence-moon-water",Vector3(-21,-2.5,28),Vector3(-150,-3.3,-22))
	game._qa_daylight=0.85
	await shot("coherence-day-shore",Vector3(-18,-1.2,28),Vector3(-28,-3.6,28))
	game._qa_daylight=0.12
	for i in [0.0,0.72,0.86,1.0]:
		lighthouse.update_abyss_watch(i,Vector3(0,0.84,139))
		await shot("coherence-watch-"+str(int(i*100)),Vector3(0,0.84,139),lighthouse.get_landmark_target())
		var pivot := lighthouse.find_child("LighthouseBeaconPivot", true, false) as Node3D
		check(pivot.global_position.distance_to((lighthouse.find_child("WatchOrigin", true, false) as Node3D).global_position)<0.1,"beam detached during bow")
	var abyss := world.get_node("Abyss") as ShoreAbyss
	var deck := abyss.find_child("ContinuousGallery",true,false) as MeshInstance3D
	var arrays := deck.mesh.surface_get_arrays(0)
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	for i in range(0,normals.size(),3):
		check(normals[i].distance_to(normals[i+1])<0.001 and normals[i].distance_to(normals[i+2])<0.001,"slab end normals bleed into the planar gallery faces")
	await shot("coherence-gallery",abyss.route_point(0.5)+Vector3.UP*0.84,abyss.route_point(0.53)+Vector3.UP)
	check(weather._rain_particles.amount_ratio<0.01,"rain follows player below the gallery shelter")
	await shot("coherence-sump",Vector3(8,-111,188),Vector3(6,-114,199))
	print("COHERENCE_%s paired_impacts=%d boat_bob=%.2fm car_lights=attached views=13"%["FAIL" if failed else "PASS",active,bob_range.y-bob_range.x])
	await game._quit_cleanly(2 if failed else 0)

func shot(label: String,at: Vector3,target: Vector3) -> void:
	game._frame_target(at,target)
	for i in 20: await process_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(OUTPUT.path_join(label+".png"))==OK,"capture failed: "+label)
