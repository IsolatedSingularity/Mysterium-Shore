extends SceneTree
var hashes := {}
var failed := false
func _initialize() -> void: run.call_deferred()
func digest(v: Variant) -> String:
	var h := HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(var_to_bytes(v));return h.finish().hex_encode()
func collect(node: Node, prefix: String) -> void:
	var key := prefix+"/"+str(node.name)
	if node is MeshInstance3D and node.mesh: hashes[key]=digest([node.transform,node.mesh.get_faces()])
	if node is CollisionShape3D: hashes[key]=digest([node.transform,node.shape.get_debug_mesh().get_faces()])
	for c in node.get_children(): collect(c,key)
func run() -> void:
	var game: Node3D=load("res://scenes/main.tscn").instantiate();root.add_child(game)
	for i in 3:await physics_frame
	var abyss: ShoreAbyss=game.get_node("ShoreWorld/Abyss")
	collect(abyss._route,"R3")
	collect(abyss.get_node("RitualBreakoff"),"Ritual")
	var result := {"hashes":hashes,"passed":true}
	if abyss.has_node("CollectorGallery"):
		var gallery: Node3D=abyss.get_node("CollectorGallery")
		var bounds := AABB();var first := true
		var count := 0
		for mesh in gallery.get_node("AuthoredAssembly").get_children():
			if not mesh is MeshInstance3D:continue
			var aabb: AABB=mesh.global_transform*mesh.get_aabb()
			bounds=aabb if first else bounds.merge(aabb);first=false
			count+=mesh.mesh.get_faces().size()/3
		var inside := 0
		for point in abyss._route.route_points:
			if bounds.grow(2.5).has_point(point+Vector3.UP):inside+=1
		result["model_world_aabb"]=str(bounds);result["route_points_within_model_aabb_2_5m_margin"]=inside
		result["model_triangles"]=count
		if inside>0:failed=true;push_error("Imported assembly bounds overlap protected route")
	var base := OS.get_environment("COLLECTOR_PROTECTED_BASE")
	if not base.is_empty():
		var previous: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(base))
		var changed := []
		for key in previous.hashes:
			if hashes.get(key)!=previous.hashes[key]:changed.append(key)
		result["changed_protected_geometry"]=changed
		if not changed.is_empty():failed=true;push_error("Protected geometry changed")
	result.passed=not failed
	FileAccess.open(OS.get_environment("COLLECTOR_PROTECTED_OUT"),FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("COLLECTOR_PROTECTED_","FAIL" if failed else "PASS"," geometry_records=",hashes.size())
	await game._quit_cleanly(2 if failed else 0)
