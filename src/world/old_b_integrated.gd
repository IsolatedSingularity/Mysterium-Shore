extends Node3D
## One authored review-only assembly, no gameplay/state or water ownership.
const MODEL := preload("res://assets/models/old_b_integrated/old_b_integrated.glb")
const QUERY_LAYER := 1 << 22
func build() -> void:
	name="OldBIntegrated"
	var assembly: Node3D=MODEL.instantiate()
	add_child(assembly)
	prepare_materials(assembly)
	add_collision(assembly)
	for fixture in JSON.parse_string(FileAccess.get_file_as_string("res://assets/models/old_b_integrated/fixtures.json")):
		var light := SpotLight3D.new();add_child(light)
		light.position=Vector3(fixture.position[0],fixture.position[1],fixture.position[2])
		light.look_at(Vector3(fixture.target[0],fixture.target[1],fixture.target[2]),Vector3.UP)
		light.light_color=Color("a7b8ad");light.light_energy=3.2;light.spot_range=21;light.spot_angle=48;light.shadow_enabled=false
func add_collision(node: Node) -> void:
	if node is MeshInstance3D and node.mesh:
		var body := StaticBody3D.new();body.name="PrototypeCollision"
		body.collision_layer=1|QUERY_LAYER;body.collision_mask=0
		var shape := CollisionShape3D.new();shape.shape=node.mesh.create_trimesh_shape()
		body.add_child(shape);node.add_child(body)
	for child in node.get_children():
		if not child is StaticBody3D:add_collision(child)

func prepare_materials(node: Node) -> void:
	if node is MeshInstance3D and node.mesh:
		for i in node.mesh.get_surface_count():
			var material: Material = node.mesh.surface_get_material(i)
			if material is StandardMaterial3D:
				material=material.duplicate()
				if "Concrete" in material.resource_name:material.albedo_color=Color(0.52,0.55,0.51);material.roughness=0.94
				node.set_surface_override_material(i,material)
	for child in node.get_children():prepare_materials(child)
