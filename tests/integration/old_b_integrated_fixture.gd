extends RefCounted
## Add the isolated candidate before inherited regression tests inspect the world.
## No test equation, tolerance, camera, route or production owner is changed.
static func attach(window: Window) -> void:
	window.child_entered_tree.connect(func(node: Node) -> void:
		if node is Node3D:
			node.ready.connect(func() -> void:
				if not node.has_node("ShoreWorld/Abyss"): return
				var abyss: Node3D = node.get_node("ShoreWorld/Abyss")
				abyss.get_node("CollectorGallery").hide()
				var candidate := preload("res://src/world/old_b_integrated.gd").new()
				abyss.add_child(candidate)
				candidate.build()
			, CONNECT_ONE_SHOT)
	)
