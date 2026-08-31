class_name ShoreGeometry
extends RefCounted

const SURFACE_SHADER_PATH := "res://shaders/environment/ps1_surface.gdshader"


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
	material.set_shader_parameter("vertex_snap", vertex_snap)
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
