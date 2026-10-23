extends Node3D
## Source-local visual phases. Ocean alone owns pickup, reach and persistence.
## R6 may subscribe to phase_event; no audio is produced here.
signal phase_event(phase: StringName, region: int, strength: float)
var kind: String
var materials: Array[ShaderMaterial] = []
var globe: Node3D
var model: Node3D
var age := 0.0
var rng := RandomNumberGenerator.new()
var hold := 0.45
var travel := 0.07
var elapsed := 1.0
var from_rotation := Quaternion.IDENTITY
var to_rotation := Quaternion.IDENTITY
var movement_count := 0
var grounded_y := NAN
var alive := true
var pressure_wait := 0.7
var pressure_elapsed := -1.0
var pressure_duration := 1.2
var pressure_region := 0
var pressure_strength := 0.0
var released := false
var deformers: Array[MeshInstance3D] = []

func build(id: String, asset_override: String = "") -> void:
	kind = id
	name = "LivingEye" if id == "amber" else "LivingBrain"
	rng.seed = 233711 if id == "amber" else 233712
	var asset := asset_override if not asset_override.is_empty() else ("eye" if id == "amber" else "brain")
	var asset_path := asset if asset.begins_with("res://") else "res://assets/models/organs/" + asset + ".glb"
	model = (load(asset_path) as PackedScene).instantiate()
	add_child(model)
	for node: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		if node.mesh.get_blend_shape_count() > 0:
			deformers.append(node)
		for surface in node.mesh.get_surface_count():
			var source := node.mesh.surface_get_material(surface)
			var posterior := source != null and "Posterior" in source.resource_name
			var tissue := 1 if id == "green" else (2 if "Optic" in node.name else (3 if posterior else 0))
			var mat := ShaderMaterial.new()
			mat.shader = preload("res://shaders/environment/living_organ.gdshader")
			mat.set_shader_parameter("tissue", tissue)
			mat.set_shader_parameter("treatment", 2 if id == "amber" else 1)
			if tissue == 0:
				mat.set_shader_parameter("anatomy", preload("res://assets/models/organs/eye-albedo.png"))
				globe = node
			node.set_surface_override_material(surface, mat)
			materials.append(mat)
		node.extra_cull_margin = 0.45 if "Optic" in node.name else 0.06
	if id == "amber":
		rotation_degrees.y = 42.0

func _physics_process(delta: float) -> void:
	if not alive: return
	age += delta
	_update_pressure(delta)
	for mat in materials: mat.set_shader_parameter("organ_clock", age)
	if kind == "green":
		if is_nan(grounded_y):
			var terrain := get_parent().get_parent().get_parent().get_node("Terrain") as ShoreTerrain
			var low := 0.0
			for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
				low = minf(low, mesh.get_aabb().position.y)
			grounded_y = terrain.ground.height(global_position.x, global_position.z) - low - 0.07
		global_position.y = grounded_y
		return
	if not is_instance_valid(globe): return
	if elapsed < travel:
		elapsed = minf(elapsed + delta, travel)
		var t := elapsed / travel
		# Minimum-jerk profile: smooth acceleration/deceleration, no uniform spin.
		t = t * t * t * (t * (t * 6.0 - 15.0) + 10.0)
		globe.quaternion = from_rotation.slerp(to_rotation, t)
		if elapsed >= travel: phase_event.emit(&"gaze_stop", -1, 0.0)
	else:
		hold -= delta
		if hold <= 0.0:
			movement_count += 1
			from_rotation = globe.quaternion
			var yaw := rng.randf_range(-0.40, 0.40)
			var pitch := rng.randf_range(-0.22, 0.22)
			var aborted := rng.randf() < 0.18
			if aborted:
				yaw = clampf(globe.rotation.y + rng.randf_range(-0.07, 0.07), -0.40, 0.40)
				pitch = globe.rotation.x
			to_rotation = Quaternion.from_euler(Vector3(pitch, yaw, 0.0))
			var amplitude := rad_to_deg(from_rotation.angle_to(to_rotation))
			travel = clampf(0.030 + amplitude * 0.0015, 0.035, 0.105)
			elapsed = 0.0
			hold = rng.randf_range(0.25, 0.85)
			if aborted: hold = rng.randf_range(0.09, 0.19)
			elif rng.randf() < 0.22: hold = rng.randf_range(1.3, 2.7)
			phase_event.emit(&"gaze_onset", -1, amplitude / 55.0)
	# Proximal nerve follows the scleral insertion; distal end stays planted.
	for mat in materials: mat.set_shader_parameter("gaze_basis", Basis(globe.quaternion))

func _update_pressure(delta: float) -> void:
	if pressure_elapsed < 0.0:
		pressure_wait -= delta
		if pressure_wait > 0.0: return
		pressure_region = (pressure_region + 1) % 2 if kind == "green" else 0
		if kind == "green" and rng.randf() < 0.16: pressure_region = 2
		pressure_duration = rng.randf_range(1.0, 1.9) if pressure_region != 2 else 0.22
		pressure_strength = rng.randf_range(0.45, 1.0)
		pressure_elapsed = 0.0
		released = false
		phase_event.emit(&"pressure_onset" if kind == "green" else &"tension", pressure_region, pressure_strength)
	pressure_elapsed += delta
	var t := clampf(pressure_elapsed / pressure_duration, 0.0, 1.0)
	var envelope := smoothstep(0.0, 0.32, t) * (1.0 - smoothstep(0.36, 1.0, t))
	if t >= 0.36 and not released:
		released = true
		phase_event.emit(&"pressure_release" if kind == "green" else &"release", pressure_region, pressure_strength)
	for mesh in deformers:
		for i in mesh.mesh.get_blend_shape_count():
			mesh.set_blend_shape_value(i, envelope * pressure_strength if i == pressure_region else 0.0)
	if t >= 1.0:
		pressure_elapsed = -1.0
		pressure_wait = rng.randf_range(0.45, 2.1)

func notify_pickup() -> void:
	if not alive: return
	phase_event.emit(&"pickup", -1, 1.0)
	alive = false
	phase_event.emit(&"cessation", -1, 0.0)
	set_physics_process(false)

func set_censored(enabled: bool) -> void:
	for mat in materials: mat.set_shader_parameter("censored", enabled)
