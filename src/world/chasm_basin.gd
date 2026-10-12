extends Node3D

signal awakened

var response_age := -1.0
var response_count := 0
var _response: AudioStreamPlayer3D
var _ocean: ShoreOcean
var approach: PackedVector3Array = []
var _lights: Array[OmniLight3D] = []
var _lamp_materials: Array[StandardMaterial3D] = []
var _lamp_colors: Array[Color] = []

## A red sea spans the chamber below the final gallery, with a swim-return ramp.
func build(abyss: ShoreAbyss,end: Vector3,tangent: Vector3,side: Vector3) -> void:
	name="RedTidalBasin"
	ShoreRedSeaState.disturbance_clock=-1000.0
	ShoreRedSeaState.rise=0.0
	ShoreRedSeaState.agitation=0.0
	var material := ShaderMaterial.new()
	material.shader=load("res://shaders/environment/abyss_ground.gdshader")
	material.set_shader_parameter("industrial",1.0)
	var center := Vector3(0,ShoreRedSeaState.LEVEL,196)
	var boundary := preload("res://src/world/chasm_water_boundary.gd").new(abyss.get_node("ExcavatedThroat").mesh,ShoreAbyss.SEGMENTS)
	var water := boundary.make_mesh()
	var blood := ShaderMaterial.new()
	blood.shader=load("res://shaders/environment/red_tide.gdshader")
	blood.set_shader_parameter("waves",PackedVector4Array(ShoreSeaState.WAVES))
	blood.set_shader_parameter("red_wave_gain",ShoreRedSeaState.GAIN)
	blood.set_shader_parameter("red_phase_speed",ShoreRedSeaState.PHASE_SPEED)
	blood.set_shader_parameter("red_crest_sharpness",ShoreRedSeaState.CREST_SHARPNESS)
	boundary.bind(blood)
	var surface := ShoreGeometry.add_static_mesh(self,"RedWater",water,blood,false)
	surface.position=center
	surface.custom_aabb=AABB(Vector3(-110,-8,-110),Vector3(220,ShoreExperience.FLOOD_RISE_METRES+18.0,220))
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# A cantilevered observation pier gives the basin a deliberate endpoint.
	var pier := BoxMesh.new()
	pier.size=Vector3(2.8,0.5,9.5)
	var pier_node := ShoreGeometry.add_static_mesh(self,"ObservationPier",pier,material,true)
	pier_node.position=end+tangent*3.8+side*3.4+Vector3.DOWN*0.22
	pier_node.basis=Basis(Vector3.UP,atan2(side.x,side.z))
	for x in [-1.32,1.32]:
		var bar := BoxMesh.new()
		bar.size=Vector3(0.10,0.10,4.75)
		var rail := ShoreGeometry.add_static_mesh(pier_node,"PierRail",bar,material,false)
		rail.position=Vector3(x,1.2,2.375)
		ShoreGeometry.add_box_collider(pier_node,"PierEdgeSupport",Vector3(x,0.65,2.375),Vector3(0.12,1.25,4.75))
		for z in [0.1,2.3,4.5]:
			var post := BoxMesh.new()
			post.size=Vector3(0.07,1.2,0.07)
			var p := ShoreGeometry.add_static_mesh(pier_node,"PierPost",post,material,false)
			p.position=Vector3(x,0.6,z)
	# Open end and submerged ramp: a swimmer can return to the existing pier.
	var ramp := SurfaceTool.new()
	ramp.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start := end+tangent*3.8+side*8.15
	var finish := start+side*7.0
	finish.y=ShoreRedSeaState.LEVEL+0.65
	var a := start-tangent*1.4
	var b := start+tangent*1.4
	var c := finish-tangent*1.4
	var d := finish+tangent*1.4
	ShoreGeometry.add_triangle(ramp,a,c,b)
	ShoreGeometry.add_triangle(ramp,b,c,d)
	ramp.generate_normals()
	ShoreGeometry.add_static_mesh(self,"SwimAccessRamp",ramp.commit(),material,true)
	var lamp := OmniLight3D.new()
	lamp.position=end+side*8.0+Vector3.UP*4.0
	lamp.light_color=Color("b17963")
	lamp.light_energy=2.1
	lamp.omni_range=38.0
	add_child(lamp)
	var rock := abyss._material.duplicate() as ShaderMaterial
	var socket := center+Vector3(6,0,3)
	ShoreBasinFloor.build(self,rock,finish,socket)
	approach=PackedVector3Array([end,start,finish,socket])
	_ocean=abyss.get_parent().get_node("Ocean") as ShoreOcean
	_ocean._build_signal("red","Embedded ritual fork",self,socket+Vector3.UP*8.5,Color("f29165"))
	var relic := _ocean.signals.red.node as Node3D
	(relic.get_node("DrownedRitualFork") as Node3D).scale=Vector3.ONE*ShoreExperience.RELIC_SCALE
	var binding := Node3D.new(); binding.name="ReachableBinding"
	relic.add_child(binding); binding.position=Vector3(-1.4,-7.0,-0.5)
	_ocean.signals.red["interaction"]=binding
	relic.get_node("SignalHalo").position=binding.position
	var seal_light := OmniLight3D.new(); seal_light.position=socket+Vector3(0,3,0)
	seal_light.light_color=Color("b68c64"); seal_light.light_energy=2.0; seal_light.omni_range=18
	add_child(seal_light)
	_response=AudioStreamPlayer3D.new()
	_response.name="AnswerFromBelow"
	_response.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/ritual/ritual_climax.wav") as AudioStream
	_response.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
	_response.position=Vector3(0,-65,196)
	_response.bus="Ritual"
	_response.attenuation_filter_cutoff_hz=12000
	_response.volume_db=3.5
	_response.panning_strength=0.15
	_response.pitch_scale=1.0/ShoreExperience.RITUAL_TIME_SCALE
	add_child(_response)
	for i in 6:
		var angle := float(i)*TAU/6.0
		var bounce := OmniLight3D.new()
		bounce.position=center+Vector3(sin(angle)*60,2.0,cos(angle)*60)
		bounce.light_color=Color("d5240e")
		bounce.light_energy=2.8
		bounce.omni_range=58.0
		add_child(bounce)
		_lights.append(bounce)

func awaken() -> void:
	if response_count>0: return
	response_count+=1
	response_age=0.0
	ShoreRedSeaState.disturbance_clock=_ocean._clock
	for node in get_parent().get_children():
		if node is MeshInstance3D and node.name.begins_with("GalleryLamp_"):
			_lamp_materials.append(node.material_override)
			_lamp_colors.append(node.material_override.albedo_color)
	_response.play()
	awakened.emit()

func reset_after_respawn() -> void:
	_response.stop()
	response_age=-1.0
	ShoreRedSeaState.disturbance_clock=-1000.0
	ShoreRedSeaState.rise=0.0
	ShoreRedSeaState.agitation=0.0
	for i in _lamp_materials.size(): _lamp_materials[i].albedo_color=_lamp_colors[i]
	for light in get_parent().get_children():
		if light is OmniLight3D: light.light_energy=2.4

func _physics_process(delta: float) -> void:
	if response_age>=0.0: response_age+=delta
	# Tests instantiate the scene below their root, so use the ancestor world.
	var sea := _ocean
	if sea != null:
		var surface := get_node("RedWater") as MeshInstance3D
		(surface.material_override as ShaderMaterial).set_shader_parameter("sea_clock",sea._clock)
		(surface.material_override as ShaderMaterial).set_shader_parameter("disturbance_age",response_age)
		(surface.material_override as ShaderMaterial).set_shader_parameter("rise",ShoreRedSeaState.rise)
		(surface.material_override as ShaderMaterial).set_shader_parameter("agitation",ShoreRedSeaState.agitation)
		for light in _lights:
			light.position.y=ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise+2.0
			light.light_energy=2.8+sin(sea._clock*1.1+light.position.x*0.14)*0.35+ShoreRedSeaState.agitation*3.0
	if response_age>=0.0:
		var authored_age := response_age/ShoreExperience.RITUAL_TIME_SCALE
		var dim := 0.16+0.24*smoothstep(3.0,8.0,authored_age)+0.30*ShoreRedSeaState.agitation*pow(0.5+0.5*sin(authored_age*11.3),4.0)
		for i in _lamp_materials.size(): _lamp_materials[i].albedo_color=_lamp_colors[i]*dim
		for light in get_parent().get_children():
			if light is OmniLight3D: light.light_energy=2.4*dim
