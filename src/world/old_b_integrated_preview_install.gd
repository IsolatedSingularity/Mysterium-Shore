extends Node
## Explicit isolated review scene only. Normal main and root installation stay intact.
func _ready() -> void:
	install.call_deferred()

func install() -> void:
	var abyss: Node3D=get_parent().get_node("ShoreWorld/Abyss")
	abyss.get_node("CollectorGallery").hide()
	var candidate := preload("res://src/world/old_b_integrated.gd").new()
	abyss.add_child(candidate)
	candidate.build()
	print("R3_OLD_B_INTEGRATED_REVIEW UNACCEPTED HOLD: maintenance access incomplete")
