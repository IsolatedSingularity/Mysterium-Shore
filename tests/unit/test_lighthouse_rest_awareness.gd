extends SceneTree
## Bounded seventh-pass safety gate, not the deferred exhaustive R1 rig suite.
var failed := false
var checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed=true
		push_error("REST_AWARENESS_FAIL "+message)

func run() -> void:
	var tower := ShoreLighthouse.new()
	root.add_child(tower); tower.build(); tower.set_process(false)
	var baseline: Node3D = load("res://artifacts/qa/r1-seventh/history/baseline_lighthouse.gd").new()
	root.add_child(baseline); baseline.build(); baseline.set_process(false)
	var lamp := tower._head.get_node("LanternRoom") as MeshInstance3D
	var dimensions := lamp.mesh.get_aabb().size
	tower.update_abyss_watch(0,Vector3(0,1,0))
	var rest_head := tower._head_pose
	var rest_beam := tower._beacon_pivot.global_basis.orthonormalized()
	var rest_spine := tower._spine_poses.duplicate()
	for eye in [Vector3(-20,1,28),Vector3(90,2,70),Vector3(60,-109,245)]:
		for influence in [0.0,0.2,0.35]:
			tower.update_abyss_watch(influence,eye); tower._process(3.0)
			check(tower._head_pose.is_equal_approx(rest_head),"dormant head responds to eye/time")
			check(tower._beacon_pivot.global_basis.orthonormalized().is_equal_approx(rest_beam),"dormant beam responds to eye/time")
			check(tower._approach_offset==Vector3.ZERO,"dormancy translates landmark")
			for i in tower.SPINE_SECTIONS:
				check(tower._spine_poses[i].is_equal_approx(rest_spine[i]) and tower._spine_angles[i]==0.0,"rest spine changed")
	check(rest_head.basis.y.is_equal_approx(Vector3.UP),"rest crown not vertical")
	check(absf(rest_beam.z.y)<0.00001,"rest beam not horizontal")
	# The authored eight-second sweep used by the existing motion recipe.
	var prior_head := rest_head.basis
	var prior_ray := -rest_beam.z
	var prior_tip := 0.0
	var prior_optical := Vector3.ZERO
	var max_head_step := 0.0
	var max_beam_step := 0.0
	var max_optical_step := 0.0
	var max_attachment_error := 0.0
	var max_seat_above_gallery := -INF
	for frame in 121:
		var influence := lerpf(0.25,1.0,float(frame)/120)
		var eye := Vector3(-5,1.49,139)
		tower.update_abyss_watch(influence,eye)
		var basis := tower._head_pose.basis
		var ray := -tower._beacon_pivot.global_basis.z.normalized()
		var tip: float = tower._spine_angles[-1]
		# atan2 avoids float32 Quaternion.angle_to noise near the dormant endpoint.
		var rotation := prior_head.inverse()*basis
		var q := rotation.get_rotation_quaternion()
		var head_step := rad_to_deg(2*atan2(Vector3(q.x,q.y,q.z).length(),absf(q.w)))
		max_head_step=maxf(max_head_step,head_step)
		max_beam_step=maxf(max_beam_step,rad_to_deg(prior_ray.angle_to(ray)))
		check(head_step<4.0 and rad_to_deg(prior_ray.angle_to(ray))<4.0,"acquisition angular jump")
		check(tip>=prior_tip-0.00001 and tip<=deg_to_rad(50.001),"bend overshoot/reversal")
		check(basis.is_equal_approx(basis.orthonormalized()) and absf(basis.determinant()-1)<0.00001,"nonrigid crown")
		check(lamp.mesh.get_aabb().size==dimensions,"crown proportions changed")
		# The tilted seat may mate inside the corbel housing, but must never
		# protrude above the gallery underside into deck, rail or lantern room.
		var seat := tower._neck.get_node("NeckStem") as MeshInstance3D
		var seat_to_head := tower._head_pose.affine_inverse()*tower._neck_pose
		for vertex in seat.mesh.get_faces():
			var local: Vector3=seat_to_head*vertex
			max_seat_above_gallery=maxf(max_seat_above_gallery,local.y)
			check(local.y<0.05,"crown seat penetrates gallery/deck")
		var optical := tower._watch_origin.global_position
		var expected := eye+(tower.landmark_position+tower._approach_offset-eye)*tower.render_scale+(tower._head_pose*tower._watch_origin.position)*(tower.apparent_scale*tower.render_scale)
		max_attachment_error=maxf(max_attachment_error,optical.distance_to(expected))
		check(optical.distance_to(expected)<0.003,"optical attachment differs from rig")
		check(tower._beacon_pivot.global_position.distance_to(optical)<0.001,"detached beam")
		if frame>0:
			max_optical_step=maxf(max_optical_step,optical.distance_to(prior_optical))
			check(optical.distance_to(prior_optical)<350.0,"large acquisition displacement")
		if influence<=0.36:
			check(head_step<0.01 and tip<deg_to_rad(0.01),"acquisition onset snaps")
		for i in tower.SPINE_SECTIONS:
			var link: Transform3D = tower._spine_poses[i]
			var end: Vector3 = tower._spine_poses[i+1].origin if i+1<tower.SPINE_SECTIONS else tower._neck_pose.origin
			check(absf(link.origin.distance_to(end)-tower.spine_length)<0.05,"section length changed")
			var previous: float = tower._spine_angles[i-1] if i>0 else 0.0
			check(link.is_finite() and absf(tower._spine_angles[i]-previous)<=tower.MAX_SPINE_JOINT+0.00001,"unstable section")
		check(tower._neck_pose.basis.is_equal_approx(tower._spine_poses[-1].basis),"independent neck bend")
		prior_head=basis; prior_ray=ray; prior_tip=tip; prior_optical=optical
	# Matched native baseline: fully acquired motion, lowering and aftermath stay put.
	var max_preserved_offset := 0.0
	var minimum_beam_dot := 1.0
	for eye in [Vector3(-20,1,100),Vector3(0,1.49,139),Vector3(-65,-60,196),Vector3(60,-85.36,245)]:
		for pressure in [0.0,0.3,0.7,1.0]:
			for rig in [tower,baseline]:
				rig.finale_pressure=pressure; rig.update_abyss_watch(1,eye)
			var offset := tower._watch_origin.global_position.distance_to(baseline._watch_origin.global_position)
			max_preserved_offset=maxf(max_preserved_offset,offset)
			check(offset<0.01,"acquired/climax optical position changed")
			# The corrected mounting translation intentionally differs locally;
			# its world-space crown and optical trajectory must remain preserved.
			check(tower._head_pose.basis.is_equal_approx(baseline._head_pose.basis),"acquired/climax crown rotation changed")
			check(tower._head.global_position.distance_to(baseline._head.global_position)<0.01,"acquired/climax crown position changed")
			var seat := tower._neck.get_node("NeckStem") as MeshInstance3D
			var seat_to_head := tower._head_pose.affine_inverse()*tower._neck_pose
			for vertex in seat.mesh.get_faces(): check((seat_to_head*vertex).y<0.05,"finale seat penetrates gallery/deck")
			for i in tower.SPINE_SECTIONS: check(tower._spine_poses[i].is_equal_approx(baseline._spine_poses[i]),"acquired/climax section changed")
			var metrics := tower.attention_metrics()
			minimum_beam_dot=minf(minimum_beam_dot,metrics.beam_dot)
			check(metrics.beam_dot>0.99999 and metrics.exact_player_residual_degrees<0.01,"acquired live aim inaccurate")
	for rig in [tower,baseline]:
		rig.finale_pressure=0; rig.persistent_red=true; rig.update_abyss_watch(0,Vector3(0,1,0)); rig._process(0)
	check(tower._head_pose.basis.is_equal_approx(baseline._head_pose.basis),"aftermath rotation changed")
	check(tower._head.global_position.distance_to(baseline._head.global_position)<0.01,"aftermath crown position changed")
	check(tower._aftermath.revealed,"aftermath towers lost")
	check(tower._monolith_materials[0].get_shader_parameter("red_attention")==1.0,"aftermath red lost")
	tower.persistent_red=false; tower.finale_pressure=0; tower.update_abyss_watch(0,Vector3(60,-90,245))
	check(tower._head_pose.is_equal_approx(rest_head) and tower._approach_offset==Vector3.ZERO,"fresh reset not dormant")
	check(tower._monolith_materials[0].get_shader_parameter("red_attention")==0.0,"fresh reset remains red")
	var report := {"checks":checks,"failed":failed,"max_seat_above_gallery_nominal_metres":max_seat_above_gallery,"max_head_step_degrees_per_15fps_sample":max_head_step,"max_beam_step_degrees_per_15fps_sample":max_beam_step,"max_optical_step_render_metres":max_optical_step,"max_attachment_error_metres":max_attachment_error,"max_preserved_optical_difference_metres":max_preserved_offset,"minimum_acquired_beam_dot":minimum_beam_dot}
	var file := FileAccess.open("res://artifacts/qa/r1-seventh/focused-checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")); file.close()
	tower.queue_free(); baseline.queue_free(); await process_frame
	ShoreResourceCatalog.clear_for_tests()
	print("REST_AWARENESS_", "FAIL" if failed else "PASS", " ",JSON.stringify(report))
	quit(2 if failed else 0)
