extends "res://tests/integration/collector_gallery_preview.gd"
var meshes := []
func gather(n: Node) -> void:
	if n is MeshInstance3D and n.mesh and n.is_visible_in_tree():
		meshes.append({"path":str(abyss.get_path_to(n)),"faces":n.global_transform*n.mesh.get_faces(),"bounds":n.global_transform*n.get_aabb()})
	for c in n.get_children():gather(c)
func trace(a: Vector3,b: Vector3) -> Array:
	var hits := []
	for m in meshes:
		if not m.bounds.has_point(a) and m.bounds.intersects_segment(a,b)==null:continue
		var best := INF
		var at := Vector3.ZERO
		var f: PackedVector3Array=m.faces
		for j in range(0,f.size(),3):
			var h: Variant=Geometry3D.segment_intersects_triangle(a,b,f[j],f[j+1],f[j+2])
			if h!=null and a.distance_to(h)<best:
				best=a.distance_to(h);at=h
		if best<INF:hits.append({"owner":m.path,"distance":best,"at":[at.x,at.y,at.z]})
	hits.sort_custom(func(x,y):return x.distance<y.distance)
	return hits.slice(0,8)
func run() -> void:
	out=OS.get_environment("COLLECTOR_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game)
	game._qa_daylight=0.12;player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	player.set_physics_process(false);game.get_node("ChasmProgression").set_process(false);game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	var aim := ShoreAbyss.CENTER+Vector3(sin(3.2)*98,-71,-cos(3.2)*98)
	await shot("landing-production",outer_lane(0.370),aim)
	gather(abyss)
	var gallery: Node3D=abyss.get_node("CollectorGallery")
	var targets := {"portal_center":Vector3(0,14,0),"portal_crown":Vector3(0,29,0),"left_abutment":Vector3(-12,15,0),"right_abutment":Vector3(12,15,0),"housing":Vector3(0,8,-10),"front_elbow":Vector3(0,8,3),"crane":Vector3(0,20,-12)}
	var rays := []
	for label in targets:
		var p: Vector3=gallery.to_global(targets[label]);var uv := eye.unproject_position(p)
		rays.append({"target":label,"world":[p.x,p.y,p.z],"screen":[uv.x,uv.y],"hits":trace(eye.global_position,p)})
	for v in [45,90,135,180,225]:
		for u in [80,160,240,320,400]:
			var p := eye.global_position+eye.project_ray_normal(Vector2(u,v))*100
			rays.append({"pixel":[u,v],"hits":trace(eye.global_position,p)})
	var route := []
	for t in [0.34375,0.355,0.370,0.385,0.40]:
		var p := abyss.route_point(t);route.append({"t":t,"point":[p.x,p.y,p.z]})
	FileAccess.open(out+"/sightlines.json",FileAccess.WRITE).store_string(JSON.stringify({"eye":str(eye.global_transform),"gallery":str(gallery.global_transform),"rays":rays,"route":route},"  "))
	abyss.get_node("IndustrialInstallation").hide()
	await shot("DIAGNOSTIC-no-V1-services",outer_lane(0.370),aim)
	abyss._route.hide()
	await shot("DIAGNOSTIC-no-services-or-R3",outer_lane(0.370),aim)
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
	await game._quit_cleanly(0)
