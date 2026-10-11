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
				var pressure_awareness:float=pressure*pressure*pressure*(10.0+pressure*(-15.0+6.0*pressure))
				check_awareness_bearing(lighthouse,eye,maxf(lighthouse.acquisition,pressure_awareness))
				var basis: Basis = lighthouse._head_pose.basis
				check(absf(basis.determinant()-1.0)<0.00001 and basis.is_equal_approx(basis.orthonormalized()), "head basis is not a proper rigid rotation")
				check(crown.scale.distance_to(Vector3.ONE)<0.00001, "animated head scale")
				check(lamp.mesh.get_aabb().size == rest_dimensions, "crown mesh dimensions changed")
				for axis in [Vector3.RIGHT, Vector3.UP, Vector3.BACK]:
					var local_span: Vector3 = rest_dimensions * axis
					check(absf((lamp.global_basis*local_span).length()/(lighthouse.render_scale*lighthouse.apparent_scale)-local_span.length())<0.1, "rendered crown dimension changed")
				# Evaluate the nominal optical offset before adding the distant base.
				# This avoids float32 cancellation in the legacy absolute-coordinate API.
				var expected: Vector3 = eye+(lighthouse.landmark_position+lighthouse._approach_offset-eye)*lighthouse.render_scale + (lighthouse._head_pose*optical.position)*(lighthouse.apparent_scale*lighthouse.render_scale)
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
				var seat := lighthouse._neck.get_node("NeckStem") as MeshInstance3D
				var seat_to_head := lighthouse._head_pose.affine_inverse()*lighthouse._neck_pose
				for vertex in seat.mesh.get_faces():
					check((seat_to_head*vertex).y<0.05,"seat penetrates gallery underside")
				if lighthouse.acquisition==1.0:
					check(float(lighthouse.attention_metrics().gross_residual_degrees)<1.0,"acquired gross -Z gaze misses nominal target")
				# The optical room must not penetrate any solid spine section. Socket and
				# corbel overlaps are intentional housings, excluded from this check.
				for vertex in lamp.mesh.get_faces():
					var nominal: Vector3 = lighthouse._head_pose * vertex
					for j in lighthouse.SPINE_SECTIONS:
						var link:Transform3D=lighthouse._spine_poses[j]
						var point: Vector3 = link.affine_inverse() * nominal
						if point.y > 0 and point.y < lighthouse.spine_length:
							var radius := lerpf(lighthouse._body_radius(j),lighthouse._body_radius(j+1),point.y/lighthouse.spine_length)
							check(Vector2(point.x, point.z).length() > radius, "lantern room intersects spine")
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
							# Offshore masonry may move below sea level during approach.
							# Only the crown is authorized to enter the shaft at climax.
					if not crown.is_ancestor_of(node):
						check(not enters_shaft(node),"main lighthouse body clips shaft")
					elif pressure<0.99:
						check(not enters_shaft(node),"crown entered shaft before climax")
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
			var bearing:Vector3=Vector3(eye.x-lighthouse.ISLAND_POSITION.x,0,eye.z-lighthouse.ISLAND_POSITION.z).normalized().rotated(Vector3.UP,lighthouse.BOW_AZIMUTH)
			check(Vector3(body.x,0,body.z).normalized().dot(bearing)>0.99999,"body bearing ignores live player")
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
			lighthouse.apparent_scale=16.0;lighthouse.render_scale=0.003
			prior_body=body;prior_head=head
	# Seventh-pass direction: a fresh session is upright and unaware of the eye.
	lighthouse.finale_pressure=0
	lighthouse.update_abyss_watch(0,Vector3(0,1,139))
	var still_head:=lighthouse._head_pose
	var prior_beam:=lighthouse._beacon_pivot.basis
	lighthouse._timer+=7.0
	lighthouse.update_abyss_watch(0,Vector3(60,-90,245))
	check(lighthouse._head_pose==still_head,"idle beam scan rotates crown")
	check(lighthouse._beacon_pivot.basis.is_equal_approx(prior_beam),"dormant beam tracks live camera")
	check(lighthouse._head_pose.basis.y.is_equal_approx(Vector3.UP),"dormant crown is not upright")
	for angle in lighthouse._spine_angles: check(angle==0.0,"dormant spine is bowed")
	# Both begin within the same progression interval; angular velocity is
	# continuous at its endpoints and there is no head-only intermediate stage.
	lighthouse.finale_pressure=0
	lighthouse.update_abyss_watch(0,Vector3(0,1,139))
	var old_tilt:=lighthouse.get_watch_angle_degrees()
	var old_spine:=rad_to_deg(lighthouse._spine_angles[-1])
	var rest_tilt:=old_tilt
	var rest_bend:=old_spine
	var previous_tilt_step:=0.0
	for step in 1001:
		lighthouse.update_abyss_watch(float(step)/1000,Vector3(0,1,139))
		var tilt:=lighthouse.get_watch_angle_degrees()
		var bend:=rad_to_deg(lighthouse._spine_angles[-1])
		if lighthouse.acquisition>0.05 and lighthouse.acquisition<0.95:
			check(bend>rest_bend,"body stopped responding during approach")
		# Test continuity of angular velocity, not the fifth-pass small sweep.
		var tilt_step:=tilt-old_tilt
		check(absf(tilt_step-previous_tilt_step)<0.005 and absf(bend-old_spine)<0.2,"acquisition velocity discontinuity")
		previous_tilt_step=tilt_step
		old_tilt=tilt;old_spine=bend
	# Acquisition must be continuous and independent of the unused idle clock.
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
	# Human-requested body-led observation at actual playable locations.
	# These are minimum perceptible-motion guards, not artistic target angles.
	for at in [Vector3(-1.72,1.64,114),Vector3(-4.99,1.49,139),Vector3(60,-109.36,245)]:
		lighthouse.finale_pressure=0
		lighthouse.update_abyss_watch(ShoreChasmProgression.influence_for_z(at.z),at)
		check(rad_to_deg(lighthouse._spine_angles[-1])>35,"approach/deep observation left body upright")
		check_awareness_bearing(lighthouse,at,lighthouse.acquisition)
		var before_bend:float=lighthouse._spine_angles[-1]
		lighthouse.finale_pressure=1;lighthouse._sync_pose()
		check(lighthouse._spine_angles[-1]>before_bend,"ritual failed to deepen body bow")
		check_awareness_bearing(lighthouse,at,1.0)
		lighthouse.update_abyss_watch(1,at)
		check(float(lighthouse.attention_metrics().exact_player_residual_degrees)<5,"crown left gross tracking to optical gimbal")
	lighthouse.finale_pressure=0;lighthouse.update_abyss_watch(0,Vector3.ZERO)
	check(float(lighthouse.attention_metrics().exact_player_residual_degrees)>45,"spawn gaze deliberately aims at live camera")
	lighthouse.finale_pressure=1;lighthouse.update_abyss_watch(1,Vector3(60,-85.36,245))
	check(enters_shaft(lamp,45.0,-1.0),"authorized finale crown did not enter below the rim")
	DirAccess.make_dir_recursive_absolute("res://artifacts/qa/r1-sixth")
	var report:=FileAccess.open("res://artifacts/qa/r1-sixth/observer-metrics.json",FileAccess.WRITE)
	report.store_string(JSON.stringify(observer_records,"  "));report.close()
	lighthouse.queue_free()
	await process_frame
	ShoreResourceCatalog.clear_for_tests()
	print("HORROR_DIRECTION_", "FAIL" if failed else "PASS", " poses=", poses, " max_optical_error_m=", max_attachment_error, " minimum_nonfoundation_height_m=", min_clearance)
	quit(2 if failed else 0)

func check_awareness_bearing(rig:ShoreLighthouse,eye:Vector3,awareness:float)->void:
	# Independent planar angle interpolation from island/player positions.
	# Full ritual pressure completes partial awareness; it must not fix bearing.
	var rest := atan2(-rig.ISLAND_POSITION.x,-rig.ISLAND_POSITION.z)+rig.BOW_AZIMUTH
	var live := atan2(eye.x-rig.ISLAND_POSITION.x,eye.z-rig.ISLAND_POSITION.z)+rig.BOW_AZIMUTH
	var angle := lerp_angle(rest,live,awareness)
	var expected_right := Vector3(-cos(angle),0,sin(angle))
	check(expected_right.distance_to(rig._spine_poses[-1].basis.x)<0.00001,
		"body bearing disagrees with live awareness blend")

func section_interval(rig:ShoreLighthouse,index:int,axis:Vector3)->Vector2:
	var pose:Transform3D=rig._spine_poses[index]
	var r0:=rig._body_radius(index)
	var r1:=rig._body_radius(index+1)
	var p0:=pose.origin.dot(axis)
	var p1:=(pose.origin+pose.basis.y*rig.spine_length).dot(axis)
	var projected_radius:=sqrt(maxf(0,1-pow(axis.dot(pose.basis.y),2)))
	return Vector2(minf(p0-r0*0.98,minf(p0-r0*projected_radius,p1-r1*projected_radius)),maxf(p0+r0*0.98,maxf(p0+r0*projected_radius,p1+r1*projected_radius)))

func enters_shaft(mesh:MeshInstance3D,envelope:=112.0,ceiling:=20.0)->bool:
	# Clip actual solid triangles to the shaft-height slab, then test their XZ
	# projection against a conservative 112 m excavation envelope.
	var bounds:AABB=mesh.global_transform*mesh.mesh.get_aabb()
	if bounds.end.y < -140 or bounds.position.y > ceiling:return false
	var nearest:=Vector2(clampf(0,bounds.position.x,bounds.end.x),clampf(196,bounds.position.z,bounds.end.z))
	if nearest.distance_to(Vector2(0,196))>envelope:return false
	var faces:=mesh.mesh.get_faces()
	for i in range(0,faces.size(),3):
		var poly:Array[Vector3]=[mesh.global_transform*faces[i],mesh.global_transform*faces[i+1],mesh.global_transform*faces[i+2]]
		for plane in [Vector2(-140,1),Vector2(ceiling,-1)]:
			var clipped:Array[Vector3]=[]
			for j in poly.size():
				var a:=poly[j];var b:=poly[(j+1)%poly.size()]
				var da:float=(a.y-plane.x)*plane.y;var db:float=(b.y-plane.x)*plane.y
				if da>=0:clipped.append(a)
				if (da>=0)!=(db>=0):clipped.append(a.lerp(b,da/(da-db)))
			poly=clipped
		if poly.is_empty():continue
		var projected:=PackedVector2Array()
		for p in poly:projected.append(Vector2(p.x,p.z))
		var center:=Vector2(0,196)
		if Geometry2D.is_point_in_polygon(center,projected):return true
		for j in projected.size():
			if Geometry2D.get_closest_point_to_segment(center,projected[j],projected[(j+1)%projected.size()]).distance_to(center)<envelope:return true
	return false
