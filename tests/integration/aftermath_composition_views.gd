extends "res://tests/integration/climax_preview.gd"
## Same frozen camera/state for old and new skyline; animation sampled separately.
func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	for i in 30: await physics_frame
	game._debug_respawn()
	var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	tower.persistent_red=true
	var candidate: Node3D=tower._aftermath
	var old_script := GDScript.new()
	old_script.source_code=FileAccess.get_file_as_string("res://docs/reviews/r2-aftermath-composition/baseline-horizon.txt")
	check(old_script.reload()==OK,"baseline source compiles")
	var baseline: Node3D=old_script.new(); tower.add_child(baseline)
	var old_shader := Shader.new()
	old_shader.code=FileAccess.get_file_as_string("res://shaders/environment/horizon_lighthouse.gdshader")
	for mat in baseline._materials: mat.shader=old_shader
	game.process_mode=Node.PROCESS_MODE_DISABLED; Engine.time_scale=0
	var respawn := player.position
	for view in [["respawn-gap",respawn,-2.2,30.0],["respawn-cluster",respawn,-0.78,30.0],
		["road-blackened",Vector3(-20,1,28),-1.38,35.0],["road-lean",Vector3(-20,1,28),0.86,40.0],
		["road-east",Vector3(-20,1,28),0.22,35.0],
		["respawn-principal",respawn,-0.985,30.0],
		["road-horizon",Vector3(-20,1,28),-1.38,0.0]]:
		player.position=view[1]; player.rotation.y=view[2]+PI; player._camera_pitch=deg_to_rad(view[3])
		player._update_head_bob(0,0,0); eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		game._process(0)
		for variant in ["baseline","candidate"]:
			var selected: Node3D=baseline if variant=="baseline" else candidate
			baseline.visible=false; candidate.visible=false
			selected.revealed=true; selected.age=20; selected._process(0)
			for i in 4: await RenderingServer.frame_post_draw
			var label: String=view[0]+"-"+variant
			root.get_texture().get_image().save_png(out+"/"+label+".png")
			var geometry := {"proxy":[],"principal":[]}
			for mesh in selected._towers: geometry.proxy.append(project_triangles(mesh))
			for mesh in tower.find_children("*","MeshInstance3D",true,false):
				if not candidate.is_ancestor_of(mesh) and not baseline.is_ancestor_of(mesh) and mesh.is_visible_in_tree():
					geometry.principal.append(project_triangles(mesh))
			var gf := FileAccess.open(out+"/"+label+"-projection.json",FileAccess.WRITE)
			gf.store_string(JSON.stringify(geometry)); gf.close()
			records.append({"file":label+".png","eye":str(eye.global_transform),"fov":eye.fov,"age":20,"towers":selected._towers.map(func(t): return {"position":str(t.global_position),"blackening":t.material_override.get_shader_parameter("blackening"),"rotation":str(t.rotation),"projected_midpoint":str(eye.unproject_position(t.global_position+t.global_basis.y*t.mesh.get_aabb().size.y*0.5))})})
	# Pointwise time series in exactly the same road view.
	baseline.visible=false; player.rotation.y=-0.78+PI; player._camera_pitch=deg_to_rad(30)
	player._update_head_bob(0,0,0)
	for age in [1.0,4.0,7.0,10.0,14.0,17.0]:
		candidate.age=age; candidate._process(0)
		for i in 4: await RenderingServer.frame_post_draw
		var label := "emergence-%02d"%int(age)
		root.get_texture().get_image().save_png(out+"/"+label+".png")
		records.append({"file":label+".png","eye":str(eye.global_transform),"fov":eye.fov,"age":age})
	# Supplemental reveal series reuses the existing respawn-gap camera, for both
	# source and candidate. The original principal-facing series above is retained.
	player.position=respawn; player.rotation.y=-2.2+PI; player._camera_pitch=deg_to_rad(30)
	player._update_head_bob(0,0,0); eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
	game._process(0)
	for age in [1.0,7.0,17.0]:
		for variant in ["baseline","candidate"]:
			baseline.visible=false; candidate.visible=false
			var selected: Node3D=baseline if variant=="baseline" else candidate
			selected.revealed=true; selected.age=age; selected._process(0)
			for i in 4: await RenderingServer.frame_post_draw
			var label: String="gap-emergence-%02d-"%int(age)+variant
			root.get_texture().get_image().save_png(out+"/"+label+".png")
			records.append({"file":label+".png","eye":str(eye.global_transform),"fov":eye.fov,"age":age})
	var report := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"frames":records,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"passed":not failed,"clock":"Frozen engine/simulation; paired camera and scene state. Shader TIME frozen by time_scale=0. Baseline source at 8a5668f; count pinned to 12 for archived source."},"  ")); report.close()
	Engine.time_scale=1; print("AFTERMATH_VIEWS_","FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)

# Geometry-only screen masks, not a material/occlusion visibility claim. Triangles
# crossing the near plane are excluded and counted, never projected backwards.
func project_triangles(mesh: MeshInstance3D) -> Dictionary:
	var triangles := []
	var clipped := 0
	for surface in mesh.mesh.get_surface_count():
		var arrays := mesh.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var indices := PackedInt32Array()
		if arrays[Mesh.ARRAY_INDEX]!=null: indices=arrays[Mesh.ARRAY_INDEX]
		var count := indices.size() if not indices.is_empty() else vertices.size()
		for offset in range(0,count,3):
			var points := []
			for corner in 3:
				var index: int=indices[offset+corner] if not indices.is_empty() else offset+corner
				var world: Vector3=mesh.global_transform*vertices[index]
				if (eye.global_transform.affine_inverse()*world).z>=-eye.near: break
				var pixel := eye.unproject_position(world)
				points.append([pixel.x,pixel.y])
			if points.size()==3: triangles.append(points)
			else: clipped+=1
	return {"name":str(mesh.get_path()),"triangles":triangles,"near_clipped_triangles":clipped}

