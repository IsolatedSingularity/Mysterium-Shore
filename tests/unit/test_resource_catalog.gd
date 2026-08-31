extends SceneTree

const CatalogScript := preload("res://src/core/resource_catalog.gd")


func _initialize() -> void:
	CatalogScript.clear_for_tests()
	var first := CatalogScript.get_resource("res://assets/sky/cannon_1k.hdr")
	var second := CatalogScript.get_resource("res://assets/sky/cannon_1k.hdr")
	var mesh_first := CatalogScript.get_mesh("res://assets/models/environment/nature/Pine_2.gltf")
	var mesh_second := CatalogScript.get_mesh("res://assets/models/environment/nature/Pine_2.gltf")
	var stats: Dictionary = CatalogScript.cache_stats()
	var counts: Dictionary = stats.get("load_counts", {})
	if first == null or first != second or mesh_first == null or mesh_first != mesh_second:
		push_error("RESOURCE_CACHE_FAIL identity")
		quit(2)
		return
	if int(counts.get("res://assets/sky/cannon_1k.hdr", 0)) != 1 or int(counts.get("res://assets/models/environment/nature/Pine_2.gltf", 0)) != 1:
		push_error("RESOURCE_CACHE_FAIL counts=" + str(counts))
		quit(2)
		return
	print("RESOURCE_CACHE_PASS resources=%d meshes=%d" % [int(stats.get("resource_count", 0)), int(stats.get("mesh_count", 0))])
	quit(0)
