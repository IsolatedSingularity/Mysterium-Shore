extends SceneTree

var failed := false
var failures:Dictionary={}
var poses := 0
var observer_records:Array=[]
var min_clearance := INF
var max_attachment_error := 0.0

func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	if not ok and not failures.has(message):
		push_error("HORROR_DIRECTION_FAIL " + message)
		failures[message]=true
	failed = failed or not ok

func run() -> void:
	var lighthouse := ShoreLighthouse.new()
	root.add_child(lighthouse)
	lighthouse.build()
	lighthouse.set_process(false)
	var crown := lighthouse._head
	var lamp := crown.get_node("LanternRoom") as MeshInstance3D
	var bounds := lamp.mesh.get_aabb()
	var optical := lighthouse._watch_origin
	check(optical.position.distance_to(bounds.get_center()) < 0.1, "WatchOrigin is not the lantern's geometric optical center")
	var rest_dimensions := bounds.size
	var tower_shader := FileAccess.get_file_as_string(ShoreLighthouse.MONOLITH_SHADER_PATH)
	var beam_shader := FileAccess.get_file_as_string(ShoreLighthouse.BEAM_SHADER_PATH)
	# The renderer must consume the same rigid node transform as attachments.
	# Reject a second vertex pose/projection path, including the old hidden arc.
	for source in [tower_shader, beam_shader]:
		for forbidden in ["POSITION =", "POSITION=", "VERTEX =", "VERTEX=", "crown_shift", "max_bend"]:
			check(forbidden not in source, "independent shader articulation/projection: " + forbidden)
	check("MODEL_MATRIX * vec4(VERTEX, 1.0)" in tower_shader, "shader surface coordinates bypass MODEL_MATRIX")
	var previous := Vector3.ZERO
	for eye in [Vector3(0, 1, 139), Vector3(-80, -2, 40), Vector3(90, 1, 130), Vector3(64, -100, 245), Vector3(-65, -80, 160)]:
		for i in 101:
			var influence := float(i)/100.0
			for pressure in [0.0, 0.3, 0.5, 0.75, 1.0]:
				lighthouse.finale_pressure = pressure
				lighthouse.update_abyss_watch(influence, eye)
				poses += 1
				var basis: Basis = lighthouse._head_pose.basis
				check(absf(basis.determinant()-1.0)<0.00001 and basis.is_equal_approx(basis.orthonormalized()), "head basis is not a proper rigid rotation")
				check(crown.scale.distance_to(Vector3.ONE)<0.00001, "animated head scale")
				check(lamp.mesh.get_aabb().size == rest_dimensions, "crown mesh dimensions changed")
				for axis in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
					var local_span: Vector3 = rest_dimensions * axis
					check(absf((lamp.global_basis*local_span).length()/(lighthouse.render_scale*lighthouse.apparent_scale)-local_span.length())<0.1, "rendered crown dimension changed")
				# Evaluate the nominal optical offset before adding the distant base.
				# This avoids float32 cancellation in the legacy absolute-coordinate API.
				var expected: Vector3 = eye+(lighthouse.landmark_position-eye)*lighthouse.render_scale + (lighthouse._head_pose*optical.position)*(lighthouse.apparent_scale*lighthouse.render_scale)
				var error := optical.global_position.distance_to(expected)
				max_attachment_error = maxf(max_attachment_error, error)
				check(error < 0.003, "nominal/renderer optical attachment disagrees")
				check(lighthouse._beacon_pivot.global_position.distance_to(optical.global_position)<0.001, "beam origin detached")
				var beam := lighthouse._beacon_pivot.get_node("LighthouseBeam") as MeshInstance3D
				var source := beam.global_transform * Vector3(0,0,lighthouse.BEAM_LENGTH*0.5)
				check(source.distance_to(optical.global_position)<0.003, "actual cone source detached from optical center")
				if lighthouse.acquisition == 1.0:
					var forward := -lighthouse._beacon_pivot.global_basis.z.normalized()
					check(forward.dot((eye-optical.global_position).normalized())>0.99999, "optical gimbal misses watcher")
				for j in lighthouse.SPINE_SECTIONS:
					var link: Transform3D = lighthouse._spine_poses[j]
					var tip: Vector3 = lighthouse._spine_poses[j+1].origin if j+1<lighthouse.SPINE_SECTIONS else lighthouse._neck_pose.origin
					check(absf(link.origin.distance_to(tip)-lighthouse.spine_length)<0.05, "rigid section length changed")
					var prior: float = lighthouse._spine_angles[j-1] if j>0 else 0.0
					check(absf(lighthouse._spine_angles[j]-prior)<=lighthouse.MAX_SPINE_JOINT+0.00001, "excessive local bend")
					check(lighthouse._spine_angles[j]>=lighthouse.MIN_SPINE_TILT-0.00001 and lighthouse._spine_angles[j]<=lighthouse.MAX_SPINE_TILT+0.00001, "folded tangent")
					if j>=3:
						var separation:Vector3=(link.origin-Vector3.UP*lighthouse.foundation_height*0.5).normalized()
						var radial_projection:=sqrt(maxf(0,1-pow(separation.y,2)))
						var base_max:=maxf(lighthouse.foundation_radius*radial_projection,lighthouse.foundation_height*separation.y+lighthouse._body_radius(0)*radial_projection)
						check(base_max<section_interval(lighthouse,j,separation).x,"spine intersects foundation")
					# Four section spacings exceed the combined rounded housing radii.
					# Exclude overlapping adjacent housings; nonlocal centreline
					# distances must exceed both tapered radial envelopes.
					for k in range(j+4,lighthouse.SPINE_SECTIONS):
						var other: Transform3D=lighthouse._spine_poses[k]
						# Finite cone + rounded housing support, rather than capsules
						# which falsely overlap along the straight tower axis.
						var axis:Vector3=(other.origin-link.origin).normalized()
						var first:=section_interval(lighthouse,j,axis)
						var second:=section_interval(lighthouse,k,axis)
						check(first.y<second.x,"nonlocal spine intersection")
				check(lighthouse._spine_poses[-1].basis.y.angle_to(lighthouse._neck_pose.basis.y)<=lighthouse.MAX_NECK_JOINT+0.0001, "upper spine to neck discontinuity")
				check(lighthouse._spine_poses[-1].basis.get_rotation_quaternion().angle_to(lighthouse._neck_pose.basis.get_rotation_quaternion())<=lighthouse.MAX_NECK_JOINT+0.001, "neck twist discontinuity")
				check((lighthouse._neck_pose*lighthouse._head.transform).is_equal_approx(lighthouse._head_pose), "independent crown rotation not applied")
				check(float(lighthouse.attention_metrics().gross_residual_degrees)<1.0,"gross -Z gaze misses nominal target")
				# The optical room must not penetrate any solid spine section. Socket and
				# corbel overlaps are intentional housings, excluded from this check.
				for vertex in lamp.mesh.get_faces():
					var nominal: Vector3 = lighthouse._head_pose * vertex
					for j in lighthouse.SPINE_SECTIONS:
						var link:Transform3D=lighthouse._spine_poses[j]
						var point: Vector3 = link.affine_inverse() * nominal
						if point.y > 0 and point.y < lighthouse.spine_length:
							var radius := lerpf(lighthouse._body_radius(j),lighthouse._body_radius(j+1),point.y/lighthouse.spine_length)
							check(Vector2(point.x, point.z).length() > radius, "lantern room intersects spine watch=%s pressure=%s eye=%s local=%s radius=%s" % [influence, pressure, eye, point, radius])
				# A giant face can cover the whole shaft without any vertex inside
				# its XY footprint. Check the foundation's full radial envelope,
				# then the minimum height of EVERY other solid vertex instead.
				var foundation_xz:=Vector2(lighthouse._rig.global_position.x,lighthouse._rig.global_position.z-196)
				check(foundation_xz.length()-lighthouse.foundation_radius*lighthouse.render_scale*lighthouse.apparent_scale>112,"foundation intersects excavation envelope")
				for node in lighthouse._rig.find_children("*", "MeshInstance3D", true, false):
					if node.name in ["LighthouseBeam", "LowerMasonry"]: continue
					for surface in node.mesh.get_surface_count():
						for vertex in node.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
							var world:Vector3=node.global_transform*vertex
							min_clearance=minf(min_clearance,world.y)
							check(world.y>20,"solid lighthouse clips shaft")
				if pressure == 0.0:
					if i > 0: check((expected-previous).length()/(lighthouse.apparent_scale*lighthouse.render_scale)<15000, "discontinuous watch pose")
					previous = expected
	# Magnification and render compression must not alter a single rig pose.
	lighthouse.finale_pressure=0.7
	lighthouse.update_abyss_watch(0.83,Vector3(60,-90,245))
	var reference_poses:=lighthouse._spine_poses.duplicate()
	var reference_head:=lighthouse._head_pose
	for magnification in [1.35,8.0,11.0,12.0,13.0,14.0,16.0]:
		for compression in [0.003,0.015]:
			lighthouse.apparent_scale=magnification
			lighthouse.render_scale=compression
			lighthouse.update_abyss_watch(0.83,Vector3(60,-90,245))
			for j in lighthouse.SPINE_SECTIONS:
				check(lighthouse._spine_poses[j].is_equal_approx(reference_poses[j]),"visual scale changed articulation")
			check(lighthouse._head_pose.is_equal_approx(reference_head),"visual scale changed gross head")
	var original_base:=lighthouse.landmark_position
	for distance in [600000.0,750000.0,950000.0,1200000.0]:
		lighthouse.landmark_position=original_base.normalized()*distance
		lighthouse.update_abyss_watch(0.83,Vector3(60,-90,245))
		check(lighthouse._head_pose.is_equal_approx(reference_head),"fictional distance changed gross head")
		for j in lighthouse.SPINE_SECTIONS:check(lighthouse._spine_poses[j].is_equal_approx(reference_poses[j]),"fictional distance changed spine")
	lighthouse.landmark_position=original_base
	lighthouse.apparent_scale=16.0
	lighthouse.render_scale=0.003
	# Hold acquisition fixed to separate live gross response from progression.
	# All are actual island approach/rim/gallery/causeway coordinates.
	for pressure in [0.0,1.0]:
		lighthouse.finale_pressure=pressure
		var eyes := [Vector3(-20,1,100),Vector3(0,1,139),Vector3(-65,-60,196),Vector3(60,-90,245)]
		var prior_body := Vector3.ZERO
		var prior_head := Vector3.ZERO
		for eye in eyes:
			lighthouse.update_abyss_watch(1.0,eye)
			var body:Vector3=lighthouse._spine_poses[-1].basis.y
			var head:Vector3=lighthouse._head_pose.basis.y
			if prior_body!=Vector3.ZERO:
				check(rad_to_deg(body.angle_to(prior_body))>0.5,"gross body ignores meaningful target movement")
				check(rad_to_deg(head.angle_to(prior_head))>0.5,"gross crown ignores meaningful target movement")
			check((-lighthouse._beacon_pivot.global_basis.z.normalized()).dot((eye-optical.global_position).normalized())>0.99999,"gross response replaced exact optical tracking")
			observer_records.append({"pressure":pressure,"eye":str(eye),"body_tangent":str(body),"head_tangent":str(head),"body_change_deg":rad_to_deg(body.angle_to(prior_body)) if prior_body!=Vector3.ZERO else 0.0,"head_change_deg":rad_to_deg(head.angle_to(prior_head)) if prior_head!=Vector3.ZERO else 0.0})
			var base_pose:Transform3D=lighthouse._head_pose
			var body_poses:=lighthouse._spine_poses.duplicate()
			for magnification in [11.0,12.0,13.0,14.0]:
				for compression in [0.003,0.015]:
					lighthouse.apparent_scale=magnification;lighthouse.render_scale=compression
					lighthouse.update_abyss_watch(1.0,eye)
					check(lighthouse._head_pose.is_equal_approx(base_pose),"live gross pose coupled to visual scale")
					for j in lighthouse.SPINE_SECTIONS:check(lighthouse._spine_poses[j].is_equal_approx(body_poses[j]),"live body pose coupled to visual scale")
			lighthouse.apparent_scale=14.0;lighthouse.render_scale=0.003
			prior_body=body;prior_head=head
	# Idle scanning moves the optical gimbal while leaving the crown motionless.
	lighthouse.update_abyss_watch(0,Vector3(0,1,139))
	var still_head:=lighthouse._head_pose
	var prior_beam:=lighthouse._beacon_pivot.basis
	lighthouse._timer+=7.0
	lighthouse._sync_pose()
	check(lighthouse._head_pose==still_head,"idle beam scan rotates crown")
	check(not lighthouse._beacon_pivot.basis.is_equal_approx(prior_beam),"idle optical scan stopped")
	# Both begin within the same progression interval; angular velocity is
	# continuous at its endpoints and there is no head-only intermediate stage.
	lighthouse.finale_pressure=0
	lighthouse.update_abyss_watch(0,Vector3(0,1,139))
	var old_tilt:=lighthouse.get_watch_angle_degrees()
	var old_spine:=rad_to_deg(lighthouse._spine_angles[-1])
	var rest_tilt:=old_tilt
	var rest_bend:=old_spine
	for step in 1001:
		lighthouse.update_abyss_watch(float(step)/1000,Vector3(0,1,139))
		var tilt:=lighthouse.get_watch_angle_degrees()
		var bend:=rad_to_deg(lighthouse._spine_angles[-1])
		if lighthouse.acquisition>0.05 and lighthouse.acquisition<0.95:
			check(absf(tilt-rest_tilt)>0.1 and bend-rest_bend>1.0,"sequential head/body acquisition")
		check(absf(tilt-old_tilt)<0.1 and absf(bend-old_spine)<0.2,"acquisition velocity discontinuity")
		old_tilt=tilt;old_spine=bend
	# A rotating scan must acquire a nearly vertical target without frame-roll
	# interpolation kicking its ray sideways. Cover the complete scan cycle.
	for scan_phase in 8:
		var old_ray:=Vector3.ZERO
		for frame in 240:
			lighthouse._timer=float(scan_phase)*3.5+float(frame)/30.0
			lighthouse.update_abyss_watch(lerpf(0.25,1.0,float(frame)/239.0),Vector3(-5,0.85,139))
			var ray:Vector3=-lighthouse._beacon_pivot.global_basis.z.normalized()
			if frame>0:check(rad_to_deg(old_ray.angle_to(ray))<2.0,"optical acquisition snapped")
			old_ray=ray
	# Finale becomes chromatically deeper while increasing volume energy;
	# cancellation restores the ordinary palette and the entire rest pose.
	lighthouse.update_abyss_watch(1.0,Vector3(60,-90,245))
	var beam_material:=lighthouse._beacon_pivot.get_node("LighthouseBeam").material_override as ShaderMaterial
	var red_color:Vector3=beam_material.get_shader_parameter("beam_color")
	var red_energy:float=beam_material.get_shader_parameter("beam_energy")
	lighthouse.finale_pressure=1.0;lighthouse._sync_pose()
	var blood_color:Vector3=beam_material.get_shader_parameter("beam_color")
	check(blood_color.y/blood_color.x<red_color.y/red_color.x,"finale red did not deepen")
	check(float(beam_material.get_shader_parameter("beam_energy"))>red_energy,"finale reduced optical energy")
	lighthouse.finale_pressure=0.0;lighthouse.update_abyss_watch(0.0,Vector3.ZERO)
	var reset_reference:=ShoreLighthouse.new()
	reset_reference.update_abyss_watch(0,Vector3.ZERO)
	check(lighthouse._spine_angles==reset_reference._spine_angles,"reset failed to restore authored rest spine")
	check(lighthouse._head_pose.is_equal_approx(reset_reference._head_pose),"reset failed to restore authored rest gaze")
	reset_reference.free()
	check(float(lighthouse._monolith_materials[0].get_shader_parameter("finale_pressure"))==0.0,"reset left pressure tint")
	# No independent crown component disappeared during batching (indexed sockets
	# must not cause unindexed roof/mullion triangles to be discarded).
	var iron := crown.get_node("GalleryDeck") as MeshInstance3D
	check(iron.mesh.get_aabb().end.y >= lighthouse.deck_height+0.08*lighthouse.lantern_axial_scale+lighthouse.roof_height+lighthouse.spire_height-0.1, "batched crown lost its roof/spire")
	for node in crown.get_children():
		if node is MeshInstance3D and node.mesh is ArrayMesh:
			check(node.mesh.get_faces().size() >= 192, "empty/incomplete crown batch")
	# Independent authored controls, checked on built geometry and rendered spans.
	for control in ["foundation_radius", "spine_length", "body_radius_scale", "lantern_radius_scale", "lantern_axial_scale", "landmark_position", "apparent_scale"]:
		var variant := ShoreLighthouse.new()
		if control == "landmark_position": variant.landmark_position *= 1.05
		else: variant.set(control, float(variant.get(control))*1.05)
		root.add_child(variant)
		variant.build()
		variant.set_process(false)
		variant.update_abyss_watch(1.0, Vector3(0,1,139))
		var mesh := variant._head.get_node("LanternRoom") as MeshInstance3D
		var dims := mesh.mesh.get_aabb().size
		check(absf(dims.x/rest_dimensions.x-(1.05 if control=="lantern_radius_scale" else 1.0))<0.00001, "radial control coupled to "+control)
		check(absf(dims.y/rest_dimensions.y-(1.05 if control=="lantern_axial_scale" else 1.0))<0.00001, "axial control coupled to "+control)
		check(absf(mesh.global_basis.x.length()/variant.render_scale-variant.apparent_scale)<0.00001, "apparent size control missing")
		check((-variant._beacon_pivot.global_basis.z.normalized()).dot((Vector3(0,1,139)-variant._watch_origin.global_position).normalized())>0.99999, "control broke head alignment: "+control)
		variant.queue_free()
	# Runtime head size remains independent of authoring height/thickness/distance.
	check(rest_dimensions.y > rest_dimensions.x and rest_dimensions.y < rest_dimensions.x*2.0, "lantern room lost bounded upright proportions")
	DirAccess.make_dir_recursive_absolute("res://artifacts/qa/r1-fifth")
	var report:=FileAccess.open("res://artifacts/qa/r1-fifth/observer-metrics.json",FileAccess.WRITE)
	report.store_string(JSON.stringify(observer_records,"  "));report.close()
	lighthouse.queue_free()
	await process_frame
	ShoreResourceCatalog.clear_for_tests()
	print("HORROR_DIRECTION_", "FAIL" if failed else "PASS", " poses=", poses, " max_optical_error_m=", max_attachment_error, " minimum_nonfoundation_height_m=", min_clearance)
	quit(2 if failed else 0)

func section_interval(rig:ShoreLighthouse,index:int,axis:Vector3)->Vector2:
	var pose:Transform3D=rig._spine_poses[index]
	var r0:=rig._body_radius(index)
	var r1:=rig._body_radius(index+1)
	var p0:=pose.origin.dot(axis)
	var p1:=(pose.origin+pose.basis.y*rig.spine_length).dot(axis)
	var projected_radius:=sqrt(maxf(0,1-pow(axis.dot(pose.basis.y),2)))
	return Vector2(minf(p0-r0*0.98,minf(p0-r0*projected_radius,p1-r1*projected_radius)),maxf(p0+r0*0.98,maxf(p0+r0*projected_radius,p1+r1*projected_radius)))
