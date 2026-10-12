extends SceneTree
var game: Node3D
var player: ShorePlayer
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,why: String) -> void:
	if not ok: failed=true; push_error("DROWNED_FAIL "+why)
func swim_to(at: Vector3,hold: bool) -> void:
	if hold: Input.action_press("swim")
	Input.action_press("move_forward")
	for i in 1600:
		var d := at-player.position
		if Vector2(d.x,d.z).length()<0.25: break
		player.rotation.y=atan2(-d.x,-d.z)
		await physics_frame
	Input.action_release("move_forward"); Input.action_release("swim")
	check(Vector2(at.x-player.position.x,at.z-player.position.z).length()<0.5,"swim return waypoint "+str(at)+" from "+str(player.position))
func run() -> void:
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	player=game.get_node("Player")
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var floor_node := basin.get_node("ChamberSedimentFill") as MeshInstance3D
	var arrays := floor_node.mesh.surface_get_arrays(0)
	var verts: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var min_normal := 1.0
	for i in verts.size():
		if verts[i].y> -125 and Vector2(verts[i].x,verts[i].z-196).length()<70:
			min_normal=minf(min_normal,normals[i].y)
	check(min_normal>0.9,"floor normals point upward "+str(min_normal))
	check(not basin.has_node("ObservationPier") and not basin.has_node("SwimAccessRamp"),"rejected platform remains")
	var ocean := game.get_node("ShoreWorld/Ocean") as ShoreOcean
	var relic: Node3D=ocean.signals.red.node
	var meshes := relic.get_node("DrownedRitualFork").find_children("*","MeshInstance3D",true,false)
	check(meshes.size()==1,"hero is one imported connected forging")
	var mesh := meshes[0] as MeshInstance3D
	check(mesh.mesh.get_aabb().size.y>31.9 and mesh.mesh.get_aabb().size.x>14.0,"metre import dimensions")
	check(mesh.material_override is ShaderMaterial,"dedicated material bound")
	var world_bounds := mesh.global_transform*mesh.mesh.get_aabb()
	for i in 30: await physics_frame
	var hits := 0
	var minimum_depth := 100.0
	for x in range(-80,81,8):
		for z in range(116,277,8):
			if Vector2(x,z-196).length()>82: continue
			var from := Vector3(x,-118,z)
			var ray := PhysicsRayQueryParameters3D.create(from,from+Vector3.DOWN*25)
			var hit := game.get_world_3d().direct_space_state.intersect_ray(ray)
			check(not hit.is_empty(),"collision hole at "+str(from))
			if not hit.is_empty():
				hits+=1
				if hit.collider.name=="ChamberSedimentFillCollision": minimum_depth=minf(minimum_depth,ShoreRedSeaState.LEVEL-hit.position.y)
	# Ray-test just inside every wall-sector at the sediment elevation.
	var boundary := preload("res://src/world/chasm_water_boundary.gd").new(game.get_node("ShoreWorld/Abyss/ExcavatedThroat").mesh,ShoreAbyss.SEGMENTS)
	for i in 320:
		var angle := TAU*i/320
		var r := boundary.radius_at(angle,-120.0)-0.65
		var from := Vector3(sin(angle)*r,-117,196-cos(angle)*r)
		var hit := game.get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(from,from+Vector3.DOWN*12))
		check(not hit.is_empty(),"wall/floor seam "+str(i))
	# Local down/up traversal uses only InputMap after one dry-landing start.
	player.position=basin.approach[0]+Vector3.UP*0.84; player.velocity=Vector3.ZERO
	for i in 30: await physics_frame
	for i in range(1,6): await swim_to(basin.approach[i],false)
	for i in 180: await physics_frame
	check(player.is_swimming and player.underwater_depth>4,"stairs enter actual deep water")
	var exploration := game.get_node("ShoreExploration")
	check(exploration._swim_hint_seen and exploration._hint_age<0 and exploration._prompt.text.is_empty(),"swim hint expires")
	# Held Space raises the swimmer back along the same continuous route.
	for i in range(4,0,-1): await swim_to(basin.approach[i],true)
	await swim_to(basin.approach[0],false)
	for i in 30: await physics_frame
	check(player.is_on_floor() and not player.is_in_water,"dry return landing")
	game._debug_respawn(); game._debug_respawn()
	for i in 10: await physics_frame
	check(exploration._hint_age<0 and exploration._hint_text.is_empty(),"reset clears transient hints")
	check(player.underwater_depth==0 and player.forced_upflow==0,"reset clears immersion/force")
	print("DROWNED_","FAIL" if failed else "PASS"," floor_rays=",hits," wall_seams=320 min_floor_depth=",minimum_depth," min_normal_y=",min_normal," relic_world_bounds=",world_bounds," bed=",basin.approach[-1]," return=",player.position)
	await game._quit_cleanly(2 if failed else 0)
