extends Node
## Nominated unaccepted preview. The inherited main scene and its owners stay intact.
func _ready() -> void:
	install.call_deferred()

func install() -> void:
	var abyss: Node3D=get_parent().get_node("ShoreWorld/Abyss")
	abyss.get_node("CollectorGallery").hide()
	var candidate := preload("res://src/world/old_b_integrated.gd").new()
	abyss.add_child(candidate)
	candidate.build()
	DisplayServer.window_set_title("Mysterium Shore | OLD B INTEGRATED | REVIEW / UNACCEPTED / HOLD")
	print("R3_OLD_B_INTEGRATED_REVIEW UNACCEPTED HOLD: maintenance access incomplete")
	if "--verify-old-b-integrated" in OS.get_cmdline_user_args():
		preload("res://src/systems/old_b_integrated_probe.gd").start(get_parent())
