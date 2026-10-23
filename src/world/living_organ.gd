extends Node3D
## Visual child only. Pickup, reach, facing, reset and persistence stay with Ocean.
var kind: String
var materials: Array[ShaderMaterial]=[]
var globe: Node3D
var age:=0.0
var rng:=RandomNumberGenerator.new()
var hold:=0.0
var travel:=0.07
var elapsed:=1.0
var from_rotation:=Quaternion.IDENTITY
var to_rotation:=Quaternion.IDENTITY
var movement_count:=0
var grounded_y:=NAN
var model: Node3D

func build(id: String) -> void:
	kind=id;name="LivingEye" if id=="amber" else "LivingBrain"
	rng.seed=233711 if id=="amber" else 233712
	model=(load("res://assets/models/organs/"+("eye" if id=="amber" else "brain")+".glb") as PackedScene).instantiate()
	add_child(model)
	for node in model.find_children("*","MeshInstance3D",true,false):
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://shaders/environment/living_organ.gdshader")
		var tissue:=1 if id=="green" else (2 if "Optic" in node.name else 0)
		mat.set_shader_parameter("tissue",tissue)
		if tissue==0:
			mat.set_shader_parameter("anatomy",preload("res://assets/models/organs/eye-albedo.png"))
			globe=node
		node.material_override=mat
		node.extra_cull_margin=0.03
		materials.append(mat)
	if id=="amber":rotation_degrees.y=42.0

func _physics_process(delta: float) -> void:
	age+=delta
	for mat in materials:mat.set_shader_parameter("organ_clock",age)
	if kind=="green":
		if is_nan(grounded_y):
			var terrain:=get_parent().get_parent().get_parent().get_node("Terrain") as ShoreTerrain
			var low:=0.0
			for mesh in model.find_children("*","MeshInstance3D",true,false):low=minf(low,mesh.get_aabb().position.y)
			grounded_y=terrain.ground.height(global_position.x,global_position.z)-low-0.07
		global_position.y=grounded_y
		return
	if not is_instance_valid(globe):return
	if elapsed<travel:
		elapsed=minf(elapsed+delta,travel)
		var t:=elapsed/travel
		t=t*t*t*(t*(t*6.0-15.0)+10.0)
		globe.quaternion=from_rotation.slerp(to_rotation,t)
	else:
		hold-=delta
		if hold<=0:
			movement_count+=1
			from_rotation=globe.quaternion
			var yaw:=rng.randf_range(-1.25,1.25)
			var pitch:=rng.randf_range(-.55,.50)
			# An aborted search lands close to the previous direction, then moves
			# again quickly. Occasional long holds punctuate the rapid saccades.
			if movement_count%5==0:
				yaw=globe.rotation.y+rng.randf_range(-.18,.18)
			to_rotation=Quaternion.from_euler(Vector3(pitch,yaw,rng.randf_range(-.08,.08)))
			travel=rng.randf_range(.045,.10);elapsed=0.0
			hold=rng.randf_range(.08,.65) if movement_count%7!=0 else rng.randf_range(1.1,1.8)

func set_censored(enabled: bool) -> void:
	for mat in materials:mat.set_shader_parameter("censored",enabled)
