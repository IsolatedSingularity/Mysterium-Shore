extends SceneTree

var failed := false
var failures:Dictionary={}
var poses := 0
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
				var source := beam.global_transform * Vector3(0, -190000, 0)
				check(source.distance_to(optical.global_position)<0.003, "actual cone source detached from optical center")
				if influence == 1.0 and pressure == 1.0:
					check(Vector2(optical.global_position.x, optical.global_position.z-196).length()<0.01, "finale optical center misses shaft opening eye=%s actual=%s"%[eye,optical.global_position])
				if lighthouse.acquisition == 1.0:
					var forward := -optical.global_basis.z.normalized()
					check(forward.dot((eye-optical.global_position).normalized())>0.99999, "optical head/beam misses watcher")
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
						var base_max:=maxf(1600*lighthouse.body_radius_scale*radial_projection,lighthouse.foundation_height*separation.y+1200*lighthouse.body_radius_scale*radial_projection)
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
				# The optical room must not penetrate any solid spine section. Socket and
				# corbel overlaps are intentional housings, excluded from this check.
				for vertex in lamp.mesh.get_faces():
					var nominal: Vector3 = lighthouse._head_pose * vertex
					for j in lighthouse.SPINE_SECTIONS:
						var link:Transform3D=lighthouse._spine_poses[j]
						var point: Vector3 = link.affine_inverse() * nominal
						if point.y > 0 and point.y < lighthouse.spine_length:
							var radius := lerpf(1200,600,(j+point.y/lighthouse.spine_length)/lighthouse.SPINE_SECTIONS)*lighthouse.body_radius_scale
							check(Vector2(point.x, point.z).length() > radius, "lantern room intersects spine watch=%s pressure=%s eye=%s local=%s radius=%s" % [influence, pressure, eye, point, radius])
				if influence == 1.0 and pressure >= 0.3:
					# Every solid vertex must stay above the shaft's top (y=0) if its
					# compressed xz is within the excavation envelope (112 m).
					for node in lighthouse._rig.find_children("*", "MeshInstance3D", true, false):
						if node.name in ["LighthouseBeam", "WaveBrokenReef"]: continue
						for surface in node.mesh.get_surface_count():
							for vertex in node.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]:
								var world: Vector3 = node.global_transform * vertex
								if Vector2(world.x, world.z-196).length() < 112:
									min_clearance = minf(min_clearance, world.y)
									check(world.y > 20, "solid lighthouse clips shaft")
				if pressure == 0.0:
					if i > 0: check(expected.distance_to(previous)<250, "discontinuous watch pose")
					previous = expected
	# No independent crown component disappeared during batching (indexed sockets
	# must not cause unindexed roof/mullion triangles to be discarded).
	var iron := crown.get_node("GalleryDeck") as MeshInstance3D
	check(iron.mesh.get_aabb().end.y > 0.125*lighthouse.lantern_axial_scale, "batched crown lost its roof/spire")
	for node in crown.get_children():
		if node is MeshInstance3D and node.mesh is ArrayMesh:
			check(node.mesh.get_faces().size() >= 192, "empty/incomplete crown batch")
	# Independent authored controls, checked on built geometry and rendered spans.
	for control in ["spine_length", "body_radius_scale", "lantern_radius_scale", "lantern_axial_scale", "landmark_position", "apparent_scale"]:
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
		check((-variant._watch_origin.global_basis.z.normalized()).dot((Vector3(0,1,139)-variant._watch_origin.global_position).normalized())>0.99999, "control broke head alignment: "+control)
		variant.queue_free()
	# Runtime head size remains independent of authoring height/thickness/distance.
	check(lighthouse.lantern_radius_scale == 47.88 and lighthouse.lantern_axial_scale == 600600, "candidate crown dimensions drifted")
	lighthouse.queue_free()
	await process_frame
	ShoreResourceCatalog.clear_for_tests()
	print("HORROR_DIRECTION_", "FAIL" if failed else "PASS", " poses=", poses, " max_optical_error_m=", max_attachment_error, " shaft_vertex_clearance_m=", min_clearance)
	quit(2 if failed else 0)

func section_interval(rig:ShoreLighthouse,index:int,axis:Vector3)->Vector2:
	var pose:Transform3D=rig._spine_poses[index]
	var r0:=lerpf(1200,600,float(index)/8)*rig.body_radius_scale
	var r1:=lerpf(1200,600,float(index+1)/8)*rig.body_radius_scale
	var p0:=pose.origin.dot(axis)
	var p1:=(pose.origin+pose.basis.y*rig.spine_length).dot(axis)
	var projected_radius:=sqrt(maxf(0,1-pow(axis.dot(pose.basis.y),2)))
	return Vector2(minf(p0-r0*0.98,minf(p0-r0*projected_radius,p1-r1*projected_radius)),maxf(p0+r0*0.98,maxf(p0+r0*projected_radius,p1+r1*projected_radius)))
