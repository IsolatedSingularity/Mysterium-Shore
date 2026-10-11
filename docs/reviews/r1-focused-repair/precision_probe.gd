extends SceneTree
func _initialize()->void:call_deferred("run")
func run()->void:
	var t:=ShoreLighthouse.new();root.add_child(t);t.build();t.set_process(false)
	var maxima:Dictionary={}
	for mode in ["original","relative_head","relative_root","both"]:
		var largest:=0.0
		for eye in [Vector3(0,1,139),Vector3(-80,-2,40),Vector3(90,1,130),Vector3(64,-100,245),Vector3(-65,-80,160)]:
			for i in 101:
				for pressure in [0.0,0.3,0.5,0.75,1.0]:
					t.finale_pressure=pressure;t.update_abyss_watch(float(i)/100,eye)
					if mode in ["relative_head","both"]:
						var inverse:=t._neck_pose.basis.inverse()
						t._head.transform=Transform3D(inverse*t._head_pose.basis,inverse*(t._head_pose.origin-t._neck_pose.origin))
					if mode in ["relative_root","both"]:
						t._rig.position=eye+(t.landmark_position+t._approach_offset-eye)*t.render_scale
					var ideal:Vector3=eye+(t.landmark_position+t._approach_offset-eye)*t.render_scale+(t._head_pose*t._watch_origin.position)*(t.apparent_scale*t.render_scale)
					largest=maxf(largest,ideal.distance_to(t._watch_origin.global_position))
		maxima[mode]=largest
	print("PRECISION_PROBE ",JSON.stringify(maxima));t.free();ShoreResourceCatalog.clear_for_tests();quit()
