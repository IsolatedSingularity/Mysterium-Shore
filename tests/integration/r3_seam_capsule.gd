extends SceneTree
## Staged physical support check, not a replacement for continuous route QA.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var world := game.get_node("ShoreWorld")
	var failures := []
	var samples := []
	for xi in 5:
		for zi in 5:
			# Exact dense-ray miss plus a 2 mm neighborhood, using the actual player.
			player.position=Vector3(world.road_center(141.0)+2.9+float(xi-2)*0.001,1.0,141.0+float(zi-2)*0.001)
			player.velocity=Vector3.ZERO
			for frame in 60: await physics_frame
			var supported: bool = player.is_on_floor() and player.position.y>0.7 and not game._is_respawning
			samples.append({"position":str(player.position),"supported":supported})
			if not supported: failures.append("Unsupported capsule "+str(player.position))
	var f := FileAccess.open(OS.get_environment("SHORE_R3_RESULT"),FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":failures.is_empty(),"failures":failures,"samples":samples,"policy":"Staged actual-player capsule support around retained point-ray miss; no changed collision layers, margins, controller or tolerances."},"  "));f.close()
	await game._quit_cleanly(0 if failures.is_empty() else 2)
