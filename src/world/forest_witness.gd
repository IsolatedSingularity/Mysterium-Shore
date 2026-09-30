extends Node3D

## One still, disproportionate silhouette. It disappears only outside the gaze.
var seen_seconds := 0.0
var completed := false
var _figure: Node3D
var _sound: AudioStreamPlayer3D
var _clock := 0.0
var _called := false
var _withdrawal := 0.0
var _head: MeshInstance3D
func build(road_curve: Callable) -> void:
	name="ForestWitness"
	var z := 111.0
	var offset := 60.0
	position=Vector3(float(road_curve.call(z))+offset,(get_parent().get_parent().get_node("Terrain") as ShoreTerrain).ground.height(float(road_curve.call(z))+offset,z),z)
	_figure=Node3D.new()
	add_child(_figure)
	_figure.scale.y=1.25
	var skin := StandardMaterial3D.new()
	skin.albedo_color=Color("252d2b")
	skin.roughness=0.96
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Continuous tapered limbs, long wrists and bowed neck, no articulated joints.
	_limb(mesh,[Vector3(-0.42,0,0),Vector3(-0.52,3.4,0.1),Vector3(-0.24,5.5,0)],[0.14,0.20,0.27])
	_limb(mesh,[Vector3(0.50,0,-0.1),Vector3(0.42,3.5,-0.1),Vector3(0.24,5.5,0)],[0.15,0.19,0.27])
	_limb(mesh,[Vector3(0,5.1,0),Vector3(0,6.7,0),Vector3(0,8.2,-0.12)],[0.36,0.50,0.43])
	for side in [-1.0,1.0]:
		_limb(mesh,[Vector3(side*0.36,8.0,0),Vector3(side*0.94,6.2,-0.2),Vector3(side*0.85,3.5,-0.32)],[0.25,0.13,0.065])
	_limb(mesh,[Vector3(0,8.0,0),Vector3(0,9.0,-0.2),Vector3(0,9.4,-0.6)],[0.19,0.14,0.17])
	mesh.generate_normals()
	ShoreGeometry.add_static_mesh(_figure,"UnbrokenSilhouette",mesh.commit(),skin,false)
	var head := SphereMesh.new()
	head.radius=0.29; head.height=0.89; head.radial_segments=12;head.rings=8
	var face := StandardMaterial3D.new()
	face.albedo_color=Color("68716a");face.roughness=1.0
	face.emission_enabled=true; face.emission=Color("343c32")
	var node := ShoreGeometry.add_static_mesh(_figure,"FeaturelessFace",head,face,false)
	node.position=Vector3(0,9.65,-0.65)
	node.rotation.x=0.35
	node.scale=Vector3(1.25,1.0,1.25)
	_head=node
	_sound=AudioStreamPlayer3D.new()
	_sound.name="HillBreath"
	_sound.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/polish/witness.wav")
	_sound.unit_size=15.0
	_sound.max_distance=65.0
	_sound.volume_db=-8.0
	_sound.position=Vector3(0,7.0,0)
	_sound.bus="Hollow"
	add_child(_sound)
	var rim := OmniLight3D.new()
	rim.name="WitnessColdRim"
	rim.position=Vector3(-2,9,2)
	rim.omni_range=16.0
	rim.light_energy=0.65
	rim.light_color=Color("899c99")
	add_child(rim)

func _process(delta: float) -> void:
	var player := get_parent().get_parent().get_parent().get_node_or_null("Player") as ShorePlayer
	if player==null: return
	_clock+=delta
	if completed:
		_withdrawal+=delta
		_sound.volume_db=lerpf(-8,-70,clampf(_withdrawal/1.5,0,1))
		if _withdrawal>1.5: _sound.stop()
		return
	var camera := player.get_node("FirstPersonCamera") as Camera3D
	var toward := global_position+Vector3.UP*7.0-camera.global_position
	var facing := (-camera.global_basis.z).dot(toward.normalized())
	if toward.length()<42.0 and player.position.y>24.0 and not _called:
		_sound.play()
		_called=true
	# The body remains planted. Only an unnaturally delayed neck correction moves.
	_head.rotation.y=sin(_clock*0.39)*0.08
	if toward.length()<45.0 and facing>0.82 and player.position.y>24.0:
		var ray := PhysicsRayQueryParameters3D.create(camera.global_position,global_position+Vector3.UP*7.0)
		ray.exclude=[player.get_rid()]
		if get_world_3d().direct_space_state.intersect_ray(ray).is_empty(): seen_seconds+=delta
	if seen_seconds>2.5 and facing<0.25:
		completed=true
		_figure.visible=false
		_sound.global_position=player.global_position+player.global_basis.z*5.0+Vector3.UP*1.2

func _limb(st: SurfaceTool,points: Array,radii: Array) -> void:
	for j in points.size()-1:
		var a: Vector3=points[j]; var b: Vector3=points[j+1]
		var axis := (b-a).normalized()
		var x := axis.cross(Vector3.FORWARD).normalized()
		var z := axis.cross(x).normalized()
		for i in 10:
			var u := x*cos(i*TAU/10.0)+z*sin(i*TAU/10.0)
			var v := x*cos((i+1)*TAU/10.0)+z*sin((i+1)*TAU/10.0)
			ShoreGeometry.add_triangle(st,a+u*radii[j],a+v*radii[j],b+u*radii[j+1])
			ShoreGeometry.add_triangle(st,a+v*radii[j],b+v*radii[j+1],b+u*radii[j+1])
