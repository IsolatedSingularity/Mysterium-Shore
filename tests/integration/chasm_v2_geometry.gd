extends SceneTree
## Independent physical envelope, triangle and frozen flood-region checks.
var failures := []
func _initialize() -> void: run.call_deferred()
func check(ok: bool, message: String) -> void:
	if not ok: failures.append(message)
func run() -> void:
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	var abyss: ShoreAbyss=game.get_node("ShoreWorld/Abyss")
	var shell: MeshInstance3D=abyss.get_node("FracturedHeadlandVolume")
	shell.get_child(0).collision_layer=1<<20
	for i in 3: await physics_frame
	var minimum_cover := INF
	var moved := 0
	var excavation=preload("res://src/world/chasm_excavation.gd")
	var space: PhysicsDirectSpaceState3D=game.get_world_3d().direct_space_state
	for d in range(0,311,5):
		for i in ShoreAbyss.SEGMENTS:
			var angle := TAU*i/ShoreAbyss.SEGMENTS
			var original := abyss.excavated_point(angle,d)
			var candidate: Vector3=excavation.point(abyss,angle,d)
			check(candidate.is_finite(),"nonfinite excavation vertex")
			if d>=85 or d<=25: check(candidate==original,"protected mouth/flood mesh changed")
			if candidate==original: continue
			moved+=1
			var origin := ShoreAbyss.CENTER+Vector3.DOWN*d
			# Do not aim precisely along the external skirt's triangle seams.
			# Probe adjacent to seams with unchanged >2 m cover, retaining misses
			# separately in the original diagnostic packet.
			var probe_angle := angle+0.0001
			var direction := Vector3(sin(probe_angle),0,-cos(probe_angle))
			var probe: Vector3=excavation.point(abyss,probe_angle,d)
			var query := PhysicsRayQueryParameters3D.create(origin,origin+direction*9000,1<<20)
			query.hit_back_faces=true
			var hit: Dictionary=space.intersect_ray(query)
			check(not hit.is_empty(),"exterior ray missed at "+str(candidate))
			if not hit.is_empty():
				var cover := origin.distance_to(hit.position)-origin.distance_to(probe)
				minimum_cover=minf(minimum_cover,cover)
				check(cover>2.0,"excavation breached exterior at "+str(candidate))
	var triangles := 0
	var installation=abyss.get_node("IndustrialInstallation")
	for node in installation.find_children("*","MeshInstance3D",true,false):
		var faces: PackedVector3Array=node.mesh.get_faces()
		for i in range(0,faces.size(),3):
			triangles+=1
			check(faces[i].is_finite() and faces[i+1].is_finite() and faces[i+2].is_finite(),"nonfinite assembly triangle")
			check((faces[i+1]-faces[i]).cross(faces[i+2]-faces[i]).length()>0.000001,"degenerate assembly triangle")
	check(abyss._route.route_points.size()==642,"route point count changed")
	var f := FileAccess.open(OS.get_environment("SHORE_V2_RESULT"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":failures.is_empty(),"failures":failures,"moved_grid_vertices":moved,"minimum_exterior_cover_m":minimum_cover,"assembly_triangles":triangles,"connections":installation.connections,"flood_policy":"All throat vertices at depth >=85 m remain exactly original; cavity floor is above flood envelope."},"  "))
	print("CHASM_V2_GEOMETRY ","PASS" if failures.is_empty() else "FAIL", " failures=",failures.size()," cover=",minimum_cover)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
