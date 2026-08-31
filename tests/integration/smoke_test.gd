extends SceneTree

const AmbienceScript := preload("res://src/audio/ambience_director.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		_fail("main scene did not load")
		return
	var game := packed.instantiate()
	root.add_child(game)
	for _frame in 60:
		await process_frame
	await create_timer(0.25).timeout
	var player := game.find_child("Player", true, false) as CharacterBody3D
	var world := game.find_child("ShoreWorld", true, false) as Node3D
	var weather := game.find_child("WeatherDirector", true, false) as Node3D
	var progression := game.find_child("ChasmProgression", true, false) as Node
	if player == null or world == null or weather == null or progression == null:
		_fail("required runtime directors are missing")
		return
	if not player.is_on_floor():
		_fail("player did not settle onto the road")
		return
	var required_nodes := [
		"Terrain", "Ocean", "Props", "Abyss", "LighthouseLandmark",
		"ColdSea", "PowerLines", "BreakdownSedan", "AbandonedWagon",
		"BurnedOverlookCar", "AbyssChasmBed", "AbyssVoidCore", "AbyssHangingRibs", "AbyssDepthMistVolume",
		"AbyssColdFissures", "AbyssApproachVeins", "ColossalLighthouseTower", "RoadCollisionBed",
		"LighthouseBeam", "VolumetricBloomCone",
	]
	for node_name in required_nodes:
		if world.find_child(node_name, true, false) == null:
			_fail("world node missing: " + node_name)
			return
	var road_bed := world.find_child("RoadCollisionBed", true, false)
	if road_bed.find_children("*", "CollisionShape3D", true, false).size() < 64:
		_fail("continuous road collision bed is incomplete")
		return
	var abyss := world.find_child("Abyss", true, false)
	if abyss == null or abyss.find_children("AbyssChamberBand_*", "MeshInstance3D", true, false).size() != 6:
		_fail("volumetric abyss chamber bands are incomplete")
		return
	if abyss.find_children("MawTooth_*", "MeshInstance3D", true, false).size() != 52:
		_fail("abyss teeth/ribs are incomplete")
		return
	for abyss_mesh_node in abyss.find_children("*", "MeshInstance3D", true, false):
		var abyss_mesh := (abyss_mesh_node as MeshInstance3D).mesh
		if abyss_mesh is PlaneMesh or abyss_mesh is QuadMesh:
			_fail("abyss still contains a presentation plane: " + abyss_mesh_node.name)
			return
	var nature_instances := 0
	var nature_batches := 0
	for node in world.find_children("NatureBatch_*", "MultiMeshInstance3D", true, false):
		var batch := node as MultiMeshInstance3D
		nature_batches += 1
		nature_instances += batch.multimesh.instance_count
	if nature_batches < 8 or nature_instances < 190:
		_fail("nature batching incomplete: batches=%d instances=%d" % [nature_batches, nature_instances])
		return
	var rain := game.find_child("GustDrivenRain", true, false) as GPUParticles3D
	if rain == null or not rain.emitting or rain.local_coords:
		_fail("world-space rain was not configured")
		return
	var rain_process := rain.process_material as ParticleProcessMaterial
	if rain_process == null or rain_process.emission_shape != ParticleProcessMaterial.EMISSION_SHAPE_BOX:
		_fail("rain emission volume is invalid")
		return
	var rain_quad := rain.draw_pass_1 as QuadMesh
	if rain_quad == null or not rain_quad.material is ShaderMaterial or not (rain_quad.material as ShaderMaterial).shader.resource_path.ends_with("rain_drop.gdshader"):
		_fail("rain is still using rectangular material streaks")
		return
	var camera := player.find_child("FirstPersonCamera", true, false) as Camera3D
	if camera == null or camera.far < 1300000.0:
		_fail("camera range cannot frame the distant lighthouse")
		return
	world.update_abyss_watch(1.0, player.global_position)
	var lighthouse := world.find_child("LighthouseLandmark", true, false)
	if lighthouse == null or absf(float(lighthouse.get_watch_angle_degrees()) - 90.0) > 0.01:
		_fail("lighthouse does not complete its 90-degree watch bend")
		return
	var tower := lighthouse.find_child("ColossalLighthouseTower", true, false)
	var tower_segment: MeshInstance3D = null
	if tower != null:
		tower_segment = tower.find_child("LowerMasonry", true, false) as MeshInstance3D
	var tower_material: Material = tower_segment.material_override if tower_segment != null else null
	if tower_material == null or not tower_material is ShaderMaterial or not (tower_material as ShaderMaterial).shader.resource_path.ends_with("lighthouse_monolith.gdshader"):
		_fail("lighthouse still uses an imported/painted texture")
		return
	var tree_batch := world.find_child("NatureBatch_Pine_2", true, false) as MultiMeshInstance3D
	if tree_batch == null or tree_batch.multimesh == null or tree_batch.multimesh.mesh == null:
		_fail("watching tree batch is missing")
		return
	var tree_material := tree_batch.multimesh.mesh.surface_get_material(0) as ShaderMaterial
	if tree_material == null or float(tree_material.get_shader_parameter("watch_influence")) < 0.99:
		_fail("trees do not receive the final watch influence")
		return
	if float(tree_material.get_shader_parameter("gothic_stretch")) < 2.80:
		_fail("tree silhouettes do not stretch during the final approach")
		return
	if world.find_children("PorcelainInsulator_*", "MeshInstance3D", true, false).size() != 36:
		_fail("authored utility poles do not expose three conductor anchors each")
		return
	if world.find_child("AbyssTerminalBarrier", true, false) != null or world.find_child("AbyssTerminalConeLeft", true, false) != null or world.find_child("AbyssTerminalConeRight", true, false) != null:
		_fail("terminal road blocker was not removed")
	if world.find_child("RoadRitualGateCollider", true, false) != null or world.find_child("RoadEntryGateCollider", true, false) != null or world.find_child("CrookedLampHook", true, false) == null:
		_fail("roadside silhouette colliders or authored lamp are invalid")
		return
	var styled_prop_found := false
	var sedan := world.find_child("BreakdownSedan", true, false)
	if sedan != null:
		var sedan_meshes: Array[MeshInstance3D] = []
		if sedan is MeshInstance3D:
			sedan_meshes.append(sedan as MeshInstance3D)
		for mesh_node in sedan.find_children("*", "MeshInstance3D", true, false):
			sedan_meshes.append(mesh_node as MeshInstance3D)
		for mesh_node in sedan_meshes:
			var mesh_instance := mesh_node as MeshInstance3D
			if mesh_instance.get_surface_override_material(0) is ShaderMaterial:
				var shader_material := mesh_instance.get_surface_override_material(0) as ShaderMaterial
				if shader_material.shader != null and shader_material.shader.resource_path.ends_with("authored_prop.gdshader"):
					styled_prop_found = true
					break
	if not styled_prop_found:
		_fail("authored props do not share the cohesive material treatment")
		return
	var stats: Dictionary = world.get_resource_cache_stats()
	var load_counts: Dictionary = stats.get("load_counts", {})
	for path in load_counts:
		if "assets/models/props/roadside/" in String(path):
			_fail("cartoon roadside asset was loaded: " + String(path))
			return
		if int(load_counts[path]) != 1:
			_fail("resource cache loaded path repeatedly: " + String(path))
			return
	if AudioServer.get_bus_index("Wind") < 0 or AudioServer.get_bus_index("Hollow") < 0 or AudioServer.get_bus_index("Maritime") < 0:
		_fail("audio buses are missing")
		return
	var ambience := game.find_child("Ambience", true, false)
	if ambience == null:
		_fail("ambience director is missing")
		return
	ambience.update_chasm_influence(1.0)
	var ost := ambience.find_child("EscalatingAbyssOST", true, false) as AudioStreamPlayer
	var ost_shadow := ambience.find_child("AbyssOSTShadow", true, false) as AudioStreamPlayer
	if ost == null or ost_shadow == null or AmbienceScript.drone_mix_db(1.0, 0.0, 0.0, 1.0) - AmbienceScript.drone_mix_db(1.0, 0.0, 0.0, 0.0) < 10.5:
		_fail("escalating OST mix is missing or outside the intended range")
		return
	var limiter_found := false
	var master_index := AudioServer.get_bus_index("Master")
	for effect_index in AudioServer.get_bus_effect_count(master_index):
		if AudioServer.get_bus_effect(master_index, effect_index) is AudioEffectHardLimiter:
			limiter_found = true
			break
	if not limiter_found:
		_fail("master hard limiter is missing")
		return
	print("SMOKE_PASS player=grounded nature_batches=%d nature_instances=%d cached_resources=%d" % [nature_batches, nature_instances, int(stats.get("resource_count", 0))])
	for node in game.find_children("*", "AudioStreamPlayer", true, false):
		var audio := node as AudioStreamPlayer
		audio.stop()
		audio.stream = null
	for node in game.find_children("*", "AudioStreamPlayer3D", true, false):
		var spatial_audio := node as AudioStreamPlayer3D
		spatial_audio.stop()
		spatial_audio.stream = null
	game.queue_free()
	for _frame in 30:
		await process_frame
	ShoreResourceCatalog.clear_for_tests()
	quit(0)


func _fail(message: String) -> void:
	push_error("SMOKE_FAIL " + message)
	quit(2)
