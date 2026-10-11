extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var tower:=ShoreLighthouse.new();root.add_child(tower);tower.build();tower.set_process(false)
	var largest:=0.0;var record:Dictionary={}
	for eye in [Vector3(0,1,139),Vector3(-80,-2,40),Vector3(90,1,130),Vector3(64,-100,245),Vector3(-65,-80,160)]:
		for i in 101:
			for pressure in [0.0,0.3,0.5,0.75,1.0]:
				tower.finale_pressure=pressure;tower.update_abyss_watch(float(i)/100,eye)
				var nominal:Vector3=eye+(tower.landmark_position+tower._approach_offset-eye)*tower.render_scale+(tower._head_pose*tower._watch_origin.position)*(tower.apparent_scale*tower.render_scale)
				var error:float=nominal.distance_to(tower._watch_origin.global_position)
				if error>largest:
					largest=error;record={"eye":str(eye),"influence":float(i)/100,"pressure":pressure,"nominal":str(nominal),"actual":str(tower._watch_origin.global_position),"error_m":error,"head_chain_error_nominal":str((tower._neck_pose*tower._head.transform).origin-tower._head_pose.origin),"beam_origin_error":tower._beacon_pivot.global_position.distance_to(tower._watch_origin.global_position)}
	print("OPTICAL_DIAGNOSTIC ",JSON.stringify(record))
	for at in [Vector3(-1.72,1.64,114),Vector3(-4.99,1.49,139),Vector3(60,-109.36,245)]:
		tower.finale_pressure=0;tower.update_abyss_watch(ShoreChasmProgression.influence_for_z(at.z),at)
		var before:Vector3=tower._spine_poses[-1].basis.x
		var a:=tower.acquisition
		tower.finale_pressure=1;tower._sync_pose()
		print("BEARING_DIAGNOSTIC ",JSON.stringify({"at":str(at),"acquisition":a,"before":str(before),"after":str(tower._spine_poses[-1].basis.x),"delta":before.distance_to(tower._spine_poses[-1].basis.x)}))
	for control in ["foundation_radius","spine_length","body_radius_scale","lantern_radius_scale","lantern_axial_scale","landmark_position","apparent_scale"]:
		print("BUILD_CONTROL ",control)
		var v:=ShoreLighthouse.new()
		if control=="landmark_position":v.landmark_position*=1.05
		else:v.set(control,float(v.get(control))*1.05)
		root.add_child(v);v.build();v.free()
	tower.free();ShoreResourceCatalog.clear_for_tests();quit()
