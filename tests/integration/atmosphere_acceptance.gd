extends SceneTree

## User-height coverage of the lip, shoulders, rain and deforming landmark.
var _failed := false
const OUTPUT_DIR := "res://artifacts/qa/"

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error("ACCEPTANCE_FAIL " + message)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(OUTPUT_DIR)
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as CharacterBody3D
	var world := game.get_node("ShoreWorld")
	var progression := game.get_node("ChasmProgression")
	var ambience := game.get_node("Ambience")
	for _i in 30:
		await physics_frame
	var space := game.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D
	var floor_samples := 0
	for z in [134.0, 138.0, 140.0, 141.6]:
		for offset in [-4.0, -2.0, 0.0, 2.0, 4.0]:
			# At the gallery mouth, x=+/-2 intersects the new guard rails.
			# Sample the walkable lane instead of spawning inside a solid rail.
			if z >= 140.0 and absf(offset)==2.0: offset=signf(offset)*1.2
			player.set_physics_process(false)
			player.velocity = Vector3.ZERO
			player.position = Vector3(world.road_center(z) + offset, 1.4, z)
			player.set_physics_process(true)
			for _frame in 24:
				await physics_frame
			_check(player.is_on_floor() and player.position.y > 0.68 and player.position.y < 1.1, "unsupported road at %.1f/%.1f" % [z, offset])
			floor_samples += 1
	player.set_physics_process(false)
	for z in [20.0, 72.0, 120.0, 139.0]:
		for offset in [-4.75, 4.75, 8.0, 16.0]:
			var x: float = world.road_center(z) + offset
			var query := PhysicsRayQueryParameters3D.create(Vector3(x, 90, z), Vector3(x, -20, z))
			query.exclude = [player.get_rid()]
			var hit := space.intersect_ray(query)
			_check(not hit.is_empty(), "missing shoulder/cliff collision %.1f/%.1f" % [z, offset])
	var throat_hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(0,5,196),Vector3(0,-320,196)))
	_check(not throat_hit.is_empty() and throat_hit.position.y > -119.0 and throat_hit.position.y < -113.0 and "ChamberBedrockFloor" in str(throat_hit.collider.get_path()),"shaft must meet the visible chamber-wide bedrock floor")
	var ocean := world.find_child("ColdSea", true, false) as MeshInstance3D
	var vertices: PackedVector3Array = ocean.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in vertices:
		_check(is_finite(v.x) and is_finite(v.y) and is_finite(v.z), "invalid ocean vertex")
	_check(ocean.mesh.get_aabb().end.z>500.0 and ocean.mesh.get_aabb().size.length()<2000.0,"ocean must cover exploration but remain bounded independently of lighthouse")
	var impacts := game.find_child("RainSurfaceImpacts", true, false) as MultiMeshInstance3D
	_check(impacts != null and impacts.multimesh.instance_count <= 96, "bounded rain impacts missing")
	_check(ambience.get_audio_telemetry().rain_playing, "rain recording not playing")
	# The gallery entrance is now guarded. Exercise a fall from the exposed rim
	# west of that route instead of requiring the player to pass through its rail.
	player.position = Vector3(-15.0, 0.82, 143.0)
	player.rotation = Vector3(0, PI, 0)
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	Input.action_press("move_forward")
	for _frame in 150:
		await physics_frame
	Input.action_release("move_forward")
	_check(player.position.z > 142.0 and player.position.y < -1.0, "controller cannot step into open abyss")
	for _frame in 420:
		await physics_frame
	_check(player.is_in_red_water and player.position.y < -113.0, "abyss fall did not reach swimmable red sea")
	game._debug_respawn()
	for _frame in 30: await physics_frame
	_check(player.position.z < 0.0 and player.position.y > 0.6, "debug reset did not reach road")
	player.set_physics_process(false)
	# Deterministic images at actual standing eye height; graphical execution only.
	if DisplayServer.get_name() != "headless":
		game._cycle_time = 42.0
		var lighthouse := world.find_child("LighthouseLandmark", true, false)
		for spec in [[82.0, 0.40], [116.0, 0.75], [139.0, 1.0]]:
			player.position = Vector3(world.road_center(spec[0]), 0.82, spec[0])
			progression.set_process(false)
			progression.force_influence_for_qa(spec[1])
			game._frame_target(player.position, lighthouse.get_landmark_target())
			for _frame in 15:
				await process_frame
			var beacon := lighthouse.find_child("LighthouseBeaconPivot", true, false) as Node3D
			_check(beacon.global_position.distance_to((lighthouse.find_child("WatchOrigin", true, false) as Node3D).global_position) < 0.01, "beacon detached from crown")
			if float(spec[1]) >= 1.0:
				for _frame in 180: await process_frame
				_check((-beacon.global_basis.z).normalized().dot((lighthouse._watcher_position-beacon.global_position).normalized())>0.9999, "watch beam misses player")
				_check((-beacon.global_basis.z).y<0.0,"bowed beacon scans into sky")
			await RenderingServer.frame_post_draw
			var output := OUTPUT_DIR.path_join("acceptance-watch-%d.png" % int(spec[0]))
			_check(root.get_texture().get_image().save_png(output) == OK, "capture save failed")
		for label in ["day", "night"]:
			game._qa_daylight = 0.85 if label == "day" else 0.12
			game._frame_target(Vector3(world.road_center(139.0), 0.82, 139), Vector3(-30, -60, 260))
			for _frame in 15:
				await process_frame
			await RenderingServer.frame_post_draw
			_check(root.get_texture().get_image().save_png(OUTPUT_DIR.path_join("acceptance-fracture-" + label + ".png")) == OK, "fracture capture save failed")
	print("ACCEPTANCE_%s floor_samples=%d shoulders=16 shaft=deep ocean=continuous rain=audible fall=reset" % ["FAIL" if _failed else "PASS", floor_samples])
	await game._quit_cleanly(2 if _failed else 0)
