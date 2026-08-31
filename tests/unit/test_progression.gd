extends SceneTree

const ProgressionScript := preload("res://src/systems/chasm_progression.gd")


func _initialize() -> void:
	var samples := [-20.0, 42.0, 70.0, 100.0, 125.0, 139.0, 170.0]
	var previous := -1.0
	for z in samples:
		var influence: float = ProgressionScript.influence_for_z(z)
		if influence < previous or influence < 0.0 or influence > 1.0:
			push_error("PROGRESSION_FAIL z=%s influence=%s previous=%s" % [z, influence, previous])
			quit(2)
			return
		previous = influence
	if ProgressionScript.influence_for_z(42.0) != 0.0 or ProgressionScript.influence_for_z(139.0) != 1.0:
		push_error("PROGRESSION_FAIL endpoints")
		quit(2)
		return
	print("PROGRESSION_PASS monotonic samples=" + str(samples.size()))
	quit(0)
