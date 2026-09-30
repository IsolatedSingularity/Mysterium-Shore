class_name ShoreGeometry
extends RefCounted

const SURFACE_SHADER_PATH := "res://shaders/environment/ps1_surface.gdshader"


static func fracture_z(x: float) -> float:
	# Flat at the severed road; irregularity grows across the headland.
	return 142.0 + smoothstep(9.0, 50.0, absf(x)) * (sin(x * 0.043) * 11.0 + sin(x * 0.117) * 3.0)


static func coast_height(offset: float, z: float) -> float:
	if absf(offset) <= 4.35:
		return 0.025
	if offset < 0.0:
		var beach := -pow(maxf(0.0, -offset - 4.35), 0.86) * 0.28
		var bedding := sin(offset * 0.38 + z * 0.10)
		var ribs := pow(maxf(0.0, bedding), 6.0) * 0.65 * smoothstep(8.0, 15.0, -offset) * smoothstep(6.0,12.0,absf(z-28.0))
		return beach + sin(z * 0.034 + offset * 0.12) * smoothstep(6.0, 20.0, -offset) * 0.45 + ribs
	var inland := offset - 4.35
	var rise := smoothstep(0.0, 36.0, inland) * 30.0 + smoothstep(24.0, 85.0, inland) * 24.0
	var headland := exp(-pow((z - 38.0) / 35.0, 2.0)) * 13.0
	var ravine := exp(-pow((z - 88.0 - inland * 0.34) / 11.0, 2.0)) * 12.0
	var shelves := sin(inland * 0.19 + z * 0.083) * 1.15 + sin(inland * 0.43 - z * 0.127) * 0.48 + sin(z * 0.072) * 2.0
	return rise + (headland - ravine + shelves) * smoothstep(1.0, 20.0, inland)


static func add_triangle(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	st.set_uv(Vector2(a.x * 0.1, a.z * 0.1))
	st.add_vertex(a)
	st.set_uv(Vector2(b.x * 0.1, b.z * 0.1))
	st.add_vertex(b)
	st.set_uv(Vector2(c.x * 0.1, c.z * 0.1))
	st.add_vertex(c)


static func make_ps1_material(base: Color, accent: Color, texture_scale: float, vertex_snap: float, wetness: float = 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(SURFACE_SHADER_PATH) as Shader
	material.set_shader_parameter("base_color", Vector3(base.r, base.g, base.b))
	material.set_shader_parameter("accent_color", Vector3(accent.r, accent.g, accent.b))
	material.set_shader_parameter("texture_scale", texture_scale)
	material.set_shader_parameter("vertex_snap", vertex_snap * 0.12)
	material.set_shader_parameter("wetness_value", wetness)
	return material


static func add_static_mesh(parent: Node3D, node_name: String, mesh: Mesh, material: Material, with_collision: bool) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = node_name
	mesh_instance.mesh = mesh
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)
	if with_collision and mesh != null:
		var body := StaticBody3D.new()
		body.name = node_name + "Collision"
		# Builders label the physical surface once. Foley reads contact metadata.
		var surface := "gravel"
		if node_name in ["CliffMass","CliffBackRidge"]: surface="grass"
		elif node_name in ["GallerySupport","ObservationPier","SwimAccessRamp","Collars"]: surface="metal"
		body.set_meta("footstep_surface",surface)
		var collision := CollisionShape3D.new()
		var shape := mesh.create_trimesh_shape()
		shape.backface_collision = true
		collision.shape = shape
		body.add_child(collision)
		mesh_instance.add_child(body)
	return mesh_instance


static func add_box_collider(parent: Node3D, node_name: String, position: Vector3, size: Vector3) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = position
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	body.add_child(collider)
	parent.add_child(body)
	return body
