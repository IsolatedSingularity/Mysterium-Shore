extends SceneTree
## Compare the admitted source, not a regenerated golden, across the full domain.
var failed:=false
func _initialize()->void:call_deferred("run")
func check(ok:bool,message:String)->void:
	if not ok:failed=true;push_error("PRECISION_FAIL "+message)
func run()->void:
	var old:Node3D=load("res://artifacts/qa/r1-repair/history/baseline_lighthouse.gd").new()
	var tower:=ShoreLighthouse.new()
	for node in [old,tower]:root.add_child(node);node.build();node.set_process(false)
	var meshes:=0
	for mesh in old._rig.find_children("*","MeshInstance3D",true,false):
		var current:MeshInstance3D=tower._rig.get_node(old._rig.get_path_to(mesh))
		check(mesh.mesh.get_surface_count()==current.mesh.get_surface_count(),"surface count changed")
		for surface in mesh.mesh.get_surface_count():
			check(var_to_bytes(mesh.mesh.surface_get_arrays(surface))==var_to_bytes(current.mesh.surface_get_arrays(surface)),"default arrays changed: "+str(mesh.name))
		meshes+=1
	var maximum:=0.0;var beam_error:=0.0;var source_error:=0.0;var minimum_dot:=1.0;var poses:=0
	for eye in [Vector3(0,1,139),Vector3(-80,-2,40),Vector3(90,1,130),Vector3(64,-100,245),Vector3(-65,-80,160)]:
		for i in 101:
			for pressure in [0.0,0.3,0.5,0.75,1.0]:
				for node in [old,tower]:node.finale_pressure=pressure;node.update_abyss_watch(float(i)/100,eye)
				check(tower._head_pose==old._head_pose and tower._neck_pose==old._neck_pose and tower._spine_poses==old._spine_poses and tower._approach_offset==old._approach_offset,"authored pose changed")
				var ideal:Vector3=eye+(tower.landmark_position+tower._approach_offset-eye)*tower.render_scale+(tower._head_pose*tower._watch_origin.position)*(tower.apparent_scale*tower.render_scale)
				maximum=maxf(maximum,ideal.distance_to(tower._watch_origin.global_position))
				beam_error=maxf(beam_error,tower._beacon_pivot.global_position.distance_to(tower._watch_origin.global_position))
				var beam:MeshInstance3D=tower._beacon_pivot.get_node("LighthouseBeam")
				source_error=maxf(source_error,(beam.global_transform*Vector3(0,0,tower.BEAM_LENGTH*0.5)).distance_to(tower._watch_origin.global_position))
				if tower.acquisition==1.0:minimum_dot=minf(minimum_dot,(-tower._beacon_pivot.global_basis.z.normalized()).dot((eye-tower._watch_origin.global_position).normalized()))
				poses+=1
	check(maximum<0.003 and beam_error<0.001 and source_error<0.003 and minimum_dot>0.99999,"strict optical gate")
	var ring_results:Array=[]
	for control in ["default","foundation_radius","spine_length","body_radius_scale","lantern_radius_scale","lantern_axial_scale","landmark_position","apparent_scale"]:
		var variant:=ShoreLighthouse.new()
		if control=="landmark_position":variant.landmark_position*=1.05
		elif control!="default":variant.set(control,float(variant.get(control))*1.05)
		root.add_child(variant);variant.build();variant.set_process(false)
		var lower:Array=variant._rig.get_node("LowerMasonry").mesh.surface_get_arrays(0)
		var upper:Array=variant._spine[0].get_node("SpineSection0").mesh.surface_get_arrays(0)
		var max_gap:=0.0;var max_normal:=0.0
		# Independently find each angular mate by minimum radial direction error.
		# Coincident duplicated triangle corners must carry identical normals.
		for j in lower[Mesh.ARRAY_VERTEX].size():
			var v:Vector3=lower[Mesh.ARRAY_VERTEX][j]
			if v.y!=variant.foundation_height:continue
			var radial:=Vector3(v.x,0,v.z);var best:=INF;var k_best:=-1
			for k in upper[Mesh.ARRAY_VERTEX].size():
				var u:Vector3=upper[Mesh.ARRAY_VERTEX][k]
				if u.y!=0:continue
				var distance:=radial.distance_to(u)
				if distance<best:best=distance;k_best=k
			max_gap=maxf(max_gap,best)
			max_normal=maxf(max_normal,(lower[Mesh.ARRAY_NORMAL][j]-upper[Mesh.ARRAY_NORMAL][k_best]).length())
		# Existing geometry bound, not a new rounded-key matching tolerance.
		check(max_gap<0.02 and max_normal<0.0001,"joint mismatch: "+control)
		ring_results.append({"control":control,"max_gap_nominal":max_gap,"max_normal_error":max_normal})
		variant.free()
	var data:={"passed":not failed,"poses":poses,"identical_default_mesh_arrays":meshes,"max_optical_m":maximum,"max_beam_pivot_m":beam_error,"max_beam_source_m":source_error,"minimum_acquired_dot":minimum_dot,"rings":ring_results}
	DirAccess.make_dir_recursive_absolute("res://artifacts/qa/r1-repair")
	var f:=FileAccess.open("res://artifacts/qa/r1-repair/precision.json",FileAccess.WRITE);f.store_string(JSON.stringify(data,"  "));f.close()
	print("PRECISION_", "FAIL " if failed else "PASS ",JSON.stringify(data))
	old.free();tower.free();ShoreResourceCatalog.clear_for_tests();quit(2 if failed else 0)
