extends "res://tests/integration/collector_gallery_sightlines.gd"
func run() -> void:
	seed(711);game=load("res://scenes/main.tscn").instantiate();root.add_child(game)
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 3:await physics_frame
	player.set_physics_process(false);player.position=outer_lane(0.370)+Vector3.UP*0.85;player.rotation=Vector3.ZERO;eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
	eye.look_at(ShoreAbyss.CENTER+Vector3(sin(3.2)*98,-71,-cos(3.2)*98),Vector3.UP)
	gather(abyss._route);gather(abyss.get_node("ExcavatedFacing"))
	var grid := []
	for y in range(10,270,20):
		for x in range(10,480,20):
			var hits := trace(eye.global_position,eye.global_position+eye.project_ray_normal(Vector2(x,y))*100)
			grid.append({"pixel":[x,y],"first":hits[0] if hits.size() else {}})
	var sections := []
	for m in meshes:
		if m.path not in ["ExcavatedFacing","DescentRoute/ConcreteCollars","DescentRoute/RailsGratingsAndCables","DescentRoute/ContinuousGallery"]:continue
		var f: PackedVector3Array=m.faces
		for i in range(0,f.size(),3):
			var points := []
			for j in 3:
				var a := f[i+j];var b := f[i+(j+1)%3]
				if (a.x+5)*(b.x+5)<0:
					var p := a.lerp(b,(-5-a.x)/(b.x-a.x))
					if p.z>250 and p.z<330 and p.y> -100 and p.y< -20:points.append([p.z,p.y])
			if points.size()==2:sections.append({"owner":m.path,"points":points})
	var bearings := []
	for s in abyss._route.support_stations:
		if absf(s.deck.x)<20 and s.deck.z>250:
			bearings.append({"deck":str(s.deck),"upper":str(s.upper),"lower":str(s.lower)})
	FileAccess.open("res://docs/reviews/collector-reveal-20261014/section-and-mask.json",FileAccess.WRITE).store_string(JSON.stringify({"eye":str(eye.global_transform),"grid":grid,"section_x":-5,"sections":sections,"bearings":bearings},"  "))
	print("SECTION_DIAGNOSIS_DONE samples=",grid.size()," bearings=",bearings.size())
	await game._quit_cleanly(0)
