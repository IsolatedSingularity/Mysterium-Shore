extends SceneTree
## Cheap candidate gate: support coverage, bearing contacts, unchanged mesh hashes.
var game: Node3D
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok: failed=true; push_error("R3_SAFETY_FAIL "+message)
func digest(value: Variant) -> String:
	var context := HashingContext.new(); context.start(HashingContext.HASH_SHA256)
	context.update(var_to_bytes(value)); return context.finish().hex_encode()
func run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var abyss: ShoreAbyss=game.get_node("ShoreWorld/Abyss")
	var gallery: Node3D=abyss._route
	for i in 3: await physics_frame
	var points: PackedVector3Array=gallery.route_points
	var coverage := 0
	for i in range(1,points.size()-1):
		var d := points[i+1]-points[i-1]
		var side := Vector3(-d.z,0,d.x).normalized()
		for lane in [-1.65,0.0,1.65]:
			var at: Vector3=points[i]+side*lane
			var query := PhysicsRayQueryParameters3D.create(at+Vector3.UP*0.5,at-Vector3.UP*0.8)
			var hit := game.get_world_3d().direct_space_state.intersect_ray(query)
			check(not hit.is_empty(),"missing floor at "+str(at))
			if not hit.is_empty():
				check(absf(hit.position.y-at.y)<0.3,"floor height at "+str(at))
				coverage+=1
	var hashes := {"route":digest(points)}
	for path in ["GallerySupport","ConcreteCollars","RedTidalBasin/RedWater","RedTidalBasin/DrownedMaintenanceStairs/SubmergedStairSupport"]:
		hashes[path]=digest((gallery.get_node(path) as MeshInstance3D).mesh.get_faces())
	for path in ["ExcavatedThroat","ExcavatedFacing"]:
		hashes[path]=digest((abyss.get_node(path) as MeshInstance3D).mesh.get_faces())
	var guards := []
	for node in gallery.get_children():
		if node is StaticBody3D and (str(node.name).begins_with("GalleryGuard") or str(node.name).begins_with("InnerGalleryGuard") or node.name=="LandingEndGuard"):
			guards.append([node.transform,node.get_child(0).shape.size])
	hashes["existing_guards"]=digest(guards)
	var bearing_count := 0
	if gallery.get("support_stations")!=null:
		check(gallery.support_stations.size()==gallery.expected_support_stations,"not every frame found both wall bearings")
		var faces: PackedVector3Array=(abyss.get_node("ExcavatedFacing") as MeshInstance3D).mesh.get_faces()
		faces.append_array((gallery.get_node("ConcreteCollars") as MeshInstance3D).mesh.get_faces())
		for station in gallery.support_stations:
			for key in ["upper","lower"]:
				var p: Vector3=station[key]
				var found := false
				for k in range(0,faces.size(),3):
					if p.y<minf(faces[k].y,minf(faces[k+1].y,faces[k+2].y))-0.001 or p.y>maxf(faces[k].y,maxf(faces[k+1].y,faces[k+2].y))+0.001: continue
					# Independent plane distance and barycentric containment.
					if on_triangle(p,faces[k],faces[k+1],faces[k+2]):
						found=true; break
				check(found,"floating bearing "+str(p))
				bearing_count+=1
	var baseline := OS.get_environment("SHORE_R3_BASELINE")
	if not baseline.is_empty():
		var before: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(baseline))
		check(before.hashes==hashes,"preserved route/collision/R2 geometry differs")
	var file := FileAccess.open(OS.get_environment("SHORE_R3_RESULT"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"coverage_rays":coverage,"bearing_contacts":bearing_count,"hashes":hashes,"engine":Engine.get_version_info()},"  "))
	print("R3_SAFETY_", "FAIL" if failed else "PASS"," coverage=",coverage," bearings=",bearing_count)
	await game._quit_cleanly(2 if failed else 0)

func on_triangle(p: Vector3,a: Vector3,b: Vector3,c: Vector3) -> bool:
	var u := b-a; var v := c-a; var w := p-a
	var n := u.cross(v)
	if n.length()<0.00001 or absf(n.normalized().dot(w))>0.002: return false
	var denominator := u.dot(u)*v.dot(v)-u.dot(v)*u.dot(v)
	var s := (w.dot(u)*v.dot(v)-w.dot(v)*u.dot(v))/denominator
	var t := (w.dot(v)*u.dot(u)-w.dot(u)*u.dot(v))/denominator
	return s>=-0.0001 and t>=-0.0001 and s+t<=1.0001
