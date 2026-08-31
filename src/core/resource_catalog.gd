class_name ShoreResourceCatalog
extends RefCounted

## Centralized resource access for runtime systems.
## Godot imports each source asset once; this catalog then reuses the imported
## resource instead of reparsing GLTF, images, fonts, or audio per instance.

static var _resources: Dictionary = {}
static var _meshes: Dictionary = {}
static var _load_counts: Dictionary = {}


static func get_resource(path: String) -> Resource:
	if _resources.has(path):
		return _resources[path] as Resource
	var resource := ResourceLoader.load(path)
	if resource == null:
		push_error("Could not load resource: " + path)
		return null
	_resources[path] = resource
	_load_counts[path] = int(_load_counts.get(path, 0)) + 1
	return resource


static func instantiate_model(path: String) -> Node3D:
	var resource := get_resource(path)
	if resource is PackedScene:
		return (resource as PackedScene).instantiate() as Node3D
	if resource is Mesh:
		var mesh_instance := MeshInstance3D.new()
		mesh_instance.mesh = resource as Mesh
		return mesh_instance
	push_error("Resource is not an instantiable 3D model: " + path)
	return null


static func get_mesh(path: String) -> Mesh:
	if _meshes.has(path):
		return _meshes[path] as Mesh
	var resource := get_resource(path)
	var mesh: Mesh = null
	if resource is Mesh:
		mesh = resource as Mesh
	elif resource is PackedScene:
		var instance := (resource as PackedScene).instantiate()
		var mesh_instance := _find_mesh_instance(instance)
		if mesh_instance != null:
			mesh = mesh_instance.mesh
		instance.free()
	if mesh != null:
		_meshes[path] = mesh
	else:
		push_error("No mesh found in model resource: " + path)
	return mesh


static func cache_stats() -> Dictionary:
	return {
		"resource_count": _resources.size(),
		"mesh_count": _meshes.size(),
		"load_counts": _load_counts.duplicate(true),
	}


static func clear_for_tests() -> void:
	_resources.clear()
	_meshes.clear()
	_load_counts.clear()


static func _find_mesh_instance(root: Node) -> MeshInstance3D:
	if root is MeshInstance3D:
		return root as MeshInstance3D
	for child in root.get_children():
		var found := _find_mesh_instance(child)
		if found != null:
			return found
	return null
