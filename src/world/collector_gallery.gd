extends Node3D
## One authored pressure gallery, no player route, interaction, or audio owner.
const ANGLE := 3.2
const RADIUS := 86.0
const FLOOR := -86.0
const MODEL := preload("res://assets/models/collector_gallery/collector_gallery.glb")

static func recess(angle: float, depth: float) -> float:
	# Flat excavation core with unequal shoulders. Nothing outside this rectangle
	# changes, including the 46/94 m collars or the 0..35 m ritual fracture panels.
	var a := fposmod(angle,TAU)
	if a<=2.94 or a>=3.48 or depth<=55.0 or depth>=85.0: return 0.0
	var lateral := smoothstep(2.94,3.08,a)*(1.0-smoothstep(3.36,3.48,a))
	var vertical := smoothstep(55.0,60.0,depth)*(1.0-smoothstep(80.0,85.0,depth))
	return 34.0*lateral*vertical

func build() -> void:
	name="CollectorGallery"
	position=ShoreAbyss.CENTER+Vector3(sin(ANGLE)*RADIUS,FLOOR,-cos(ANGLE)*RADIUS)
	rotation.y=-ANGLE
	var assembly := MODEL.instantiate()
	assembly.name="AuthoredAssembly"; add_child(assembly)
	prepare_materials(assembly)
	# Restrained practical fixtures share the modeled lamp locations. Each light
	# belongs to this enclosure; the existing world environment is untouched.
	for at in [Vector3(-10,21.4,-8),Vector3(10,21.4,-18),Vector3(-9,11.4,-25)]:
		var light := OmniLight3D.new();light.name="GalleryPractical"
		light.position=at;light.light_color=Color(0.88,0.79,0.64)
		light.light_energy=5.0;light.omni_range=28.0;light.omni_attenuation=0.7
		light.shadow_enabled=true;add_child(light)

func prepare_materials(node: Node) -> void:
	if node is MeshInstance3D:
		for i in node.mesh.get_surface_count():
			var material: StandardMaterial3D=node.mesh.surface_get_material(i).duplicate()
			# Same fog policy as the pre-existing excavation and installation.
			material.disable_fog=true
			if material.resource_name.begins_with("Concrete_"): material.albedo_color=Color(0.66,0.69,0.67)
			elif material.resource_name.begins_with("Aged_steel"): material.albedo_color=Color(0.25,0.30,0.31)
			elif material.resource_name.begins_with("Pressure_housing"): material.albedo_color=Color(0.31,0.40,0.36)
			node.set_surface_override_material(i,material)
	for child in node.get_children(): prepare_materials(child)
