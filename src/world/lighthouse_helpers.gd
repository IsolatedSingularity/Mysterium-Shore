extends RefCounted


static func build_beacon(lh: ShoreLighthouse) -> void:
	lh._beacon_pivot = lh._joint(lh._watch_origin, "LighthouseBeaconPivot")
	var beam := MeshInstance3D.new()
	beam.name = "LighthouseBeam"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(lh.BEAM_RADIUS * 2, lh.BEAM_RADIUS * 2, lh.BEAM_LENGTH)
	beam.mesh = mesh
	beam.position.z = -lh.BEAM_LENGTH * 0.5
	var mat := ShaderMaterial.new()
	mat.shader = ShoreResourceCatalog.get_resource(lh.BEAM_SHADER_PATH) as Shader
	mat.set_shader_parameter("beam_length", lh.BEAM_LENGTH)
	mat.set_shader_parameter("beam_radius", lh.BEAM_RADIUS)
	mat.set_shader_parameter("beam_source_radius", lh.BEAM_SOURCE_RADIUS)
	beam.material_override = mat
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lh._beacon_pivot.add_child(beam)
	lh._contact_light = SpotLight3D.new()
	lh._contact_light.name = "BeaconSurfaceLight"
	lh._contact_light.spot_range = 160.0
	lh._contact_light.spot_angle = 38.0
	lh._contact_light.spot_attenuation = 0.55
	lh._contact_light.shadow_enabled = true
	lh._contact_light.light_energy = 0.0
	lh.add_child(lh._contact_light)


static func build_reef(lh: ShoreLighthouse) -> void:
	lh._reef_root = lh._joint(lh, "LighthouseReef")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ring in 3:
		for i in 64:
			var a := _reef_point(ring, i * TAU / 64.0)
			var b := _reef_point(ring, (i + 1) * TAU / 64.0)
			var c := _reef_point(ring + 1, i * TAU / 64.0)
			var d := _reef_point(ring + 1, (i + 1) * TAU / 64.0)
			ShoreGeometry.add_triangle(st, a, c, b)
			ShoreGeometry.add_triangle(st, b, c, d)
	st.generate_normals()
	var mat := lh._material(Color("273532"), 0.0)
	mat.set_shader_parameter("reef", true)
	var reef := ShoreGeometry.add_static_mesh(lh._reef_root, "WaveBrokenReef", st.commit(), mat, false)
	reef.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _reef_point(ring: int, angle: float) -> Vector3:
	var radii := [41000.0, 61000.0, 87000.0, 125000.0]
	var heights := [1900.0, 2900.0, 180.0, -850.0]
	var rough := sin(angle * 7.0) * 0.08 + sin(angle * 13.0 + 0.7) * 0.045
	var fissure := pow(1.0 - absf(sin(angle * 1.5 + 0.3)), 12.0)
	var r: float = radii[ring] * (1.0 + rough - fissure * 0.10 * float(ring) / 3.0)
	var cut: float = [0.0, 500.0, 900.0, 0.0][ring]
	return Vector3(cos(angle) * r, heights[ring] * (0.75 + 0.25 * sin(angle * 9.0)) - fissure * cut, sin(angle) * r)


static func attention_metrics(lh: ShoreLighthouse) -> Dictionary:
	var optical := lh._head_pose * Vector3(0, lh.deck_height + 0.04 * lh.lantern_axial_scale, 0)
	var gross := -lh._head_pose.basis.z
	var actual := (lh._watcher_position - lh._watch_origin.global_position).normalized()
	var beam := -lh._beacon_pivot.global_basis.orthonormalized().z
	var target := lh.canonical_attention_target()
	var rest_bearing := lh._watcher_position - lh.ISLAND_POSITION
	return {
		"live_player": str(lh._watcher_position),
		"canonical_target": str(target),
		"body_bearing": str(Vector3(lh._spine_poses[-1].basis.y.x, 0, lh._spine_poses[-1].basis.y.z).normalized()),
		"bend_plane_bearing": str(Vector3(rest_bearing.x, 0, rest_bearing.z).normalized().rotated(Vector3.UP, lh.BOW_AZIMUTH)),
		"signed_tip_degrees": rad_to_deg(lh._spine_angles[-1]),
		"gross_forward": str(gross),
		"gross_residual_degrees": rad_to_deg(gross.angle_to((target - optical).normalized())),
		"actual_player_ray": str(actual),
		"gimbal_correction_degrees": rad_to_deg(gross.angle_to(beam)),
		"exact_player_residual_degrees": rad_to_deg(gross.angle_to(actual)),
		"beam_dot": beam.dot(actual),
	}
