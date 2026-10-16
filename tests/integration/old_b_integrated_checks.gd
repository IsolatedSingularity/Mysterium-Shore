extends "res://tests/integration/nihei_composition_study.gd"
const CANDIDATE_LAYER := 1 << 22
const PROTECTED_LAYER := 1 << 23
var diagnostics: Node3D
func protect(n: Node) -> void:
	if n is MeshInstance3D and n.mesh and not str(n.name)=="RedWater":
		var body := StaticBody3D.new();body.collision_layer=PROTECTED_LAYER;body.collision_mask=0
		body.set_meta("owner_path",str(abyss.get_path_to(n)));diagnostics.add_child(body);body.global_transform=n.global_transform
		var shape := CollisionShape3D.new();shape.shape=n.mesh.create_trimesh_shape();body.add_child(shape)
	for c in n.get_children():protect(c)
func run() -> void:
	out=OS.get_environment("OLD_B_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);game._qa_daylight=0.12
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	player.set_physics_process(false);before=preserved()
	var facing_before := hash_value(abyss.get_node("ExcavatedFacing").mesh.get_faces())
	var candidate := preload("res://src/world/old_b_integrated.gd").new();abyss.add_child(candidate);candidate.build()
	diagnostics=Node3D.new();game.add_child(diagnostics);protect(abyss._route);protect(abyss.get_node("RitualBreakoff"))
	for i in 3:await physics_frame
	var space := player.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new();query.shape=player.get_node("PlayerCollider").shape
	query.collision_mask=CANDIDATE_LAYER;query.margin=player.safe_margin
	var route: PackedVector3Array=abyss._route.route_points;var rows := [];var sweeps := [];var samples := 0
	for lane in [-1.65,0.0,1.65]:
		for i in route.size():
			var direction: Vector3=route[mini(i+1,route.size()-1)]-route[maxi(0,i-1)];direction.y=0;direction=direction.normalized()
			var side := Vector3(direction.z,0,-direction.x);var at: Vector3=route[i]+Vector3.UP*0.85+side*lane
			query.transform=Transform3D(Basis.IDENTITY,at);query.motion=Vector3.ZERO;samples+=1
			for hit in space.intersect_shape(query,256):rows.append({"route_index":i,"lane":lane,"batch":str(hit.collider.get_parent().name),"position":vec(at)})
			if i+1<route.size():
				query.motion=route[i+1]-route[i];var cast := space.cast_motion(query)
				if cast[0]<1.0:sweeps.append({"route_index":i,"lane":lane,"safe_fraction":cast[0]})
	var contacts := [];query.collision_mask=PROTECTED_LAYER;query.margin=0;query.motion=Vector3.ZERO;query.transform=Transform3D.IDENTITY
	for part in JSON.parse_string(FileAccess.get_file_as_string("res://art_source/old_b_integrated/collision-convex-parts.json")):
		var points := PackedVector3Array()
		for p in part.vertices:points.append(Vector3(p[0],p[1],p[2]))
		var shape := ConvexPolygonShape3D.new();shape.points=points;query.shape=shape
		for hit in space.intersect_shape(query,256):contacts.append({"part":part.name,"protected_owner":hit.collider.get_meta("owner_path")})
	var rock := [];var facing: PackedVector3Array=abyss.get_node("ExcavatedFacing").mesh.get_faces()
	for seat in JSON.parse_string(FileAccess.get_file_as_string("res://art_source/old_b_integrated/rock-contacts.json")):
		var p := Vector3(seat.wall[0],seat.wall[1],seat.wall[2]);var r := Vector3(sin(seat.angle),0,-cos(seat.angle))
		var best := INF;var measured := Vector3.ZERO
		for j in range(0,facing.size(),3):
			var h: Variant=Geometry3D.segment_intersects_triangle(p-r*2,p+r*2,facing[j],facing[j+1],facing[j+2])
			if h!=null and p.distance_to(h)<best:best=p.distance_to(h);measured=h
		rock.append({"name":seat.name,"survey_error_m":best if best<INF else null,"surface_found":best<INF,"actual_embed_m":seat.embed_metres-(measured-p).dot(r) if best<INF else null})
	after=preserved();var changed := []
	for key in before:
		if before[key]!=after.get(key):changed.append(key)
	var result := {"capsule_radius":0.34,"capsule_height":1.55,"margin":player.safe_margin,"samples":samples,"overlaps":rows,"swept_conflicts":sweeps,"protected_contacts":contacts,"rock_contacts":rock,"protected_records":before.size(),"changed_protected":changed,"protected_before":before,"protected_after":after,"facing_unchanged":facing_before==hash_value(facing),"method":"Actual imported visible triangle collision for capsule overlap and sweep. Conservative pre-bevel convex parts against protected rendered triangles at zero margin; positive contacts require inspection. Actual facing triangle intersections for rock seats. No protected owner altered."}
	write_json("candidate-checks.json",result)
	print("CANDIDATE_CHECK samples=",samples," overlaps=",rows.size()," sweeps=",sweeps.size()," protected_contacts=",contacts.size()," identity_changes=",changed.size())
	await game._quit_cleanly(0 if rows.is_empty() and sweeps.is_empty() and contacts.is_empty() and changed.is_empty() else 2)
