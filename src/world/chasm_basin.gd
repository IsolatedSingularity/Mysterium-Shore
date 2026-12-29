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

## A deep flooded excavation, sediment bed, submerged stairs and buried relic.
func build(abyss: ShoreAbyss,end: Vector3,tangent: Vector3,side: Vector3) -> void:
	name="RedTidalBasin"
	ShoreRedSeaState.disturbance_clock=-1000.0
	ShoreRedSeaState.rise=0.0
	ShoreRedSeaState.rise_velocity=0.0
	ShoreRedSeaState.agitation=0.0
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
	preload("res://src/world/water_interface.gd").attach(blood)
	var surface := ShoreGeometry.add_static_mesh(self,"RedWater",water,blood,false)
	surface.position=center
	surface.custom_aabb=AABB(Vector3(-110,-8,-110),Vector3(220,ShoreExperience.FLOOD_RISE_METRES+18.0,220))
	surface.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	RenderingServer.frame_pre_draw.connect(_sync_water_surface)
	var socket := center+Vector3(6,0,3)
	socket.y=ShoreBasinFloor.height(Vector2(socket.x,socket.z),Vector2(end.x,end.z),Vector2(socket.x,socket.z))
	var sediment := StandardMaterial3D.new()
	sediment.albedo_texture=load("res://assets/textures/environment/sediment/damp_sand_diff_1k.jpg")
	sediment.normal_enabled=true
	sediment.normal_texture=load("res://assets/textures/environment/sediment/damp_sand_nor_gl_1k.jpg")
	sediment.normal_scale=0.6; sediment.roughness=0.96
	ShoreBasinFloor.build(self,sediment,end,socket)
	approach=preload("res://src/world/drowned_stairs.gd").build(self,end,tangent,side,socket)
	approach.append(socket)
	_ocean=abyss.get_parent().get_node("Ocean") as ShoreOcean
	_ocean._build_signal("red","Embedded ritual fork",self,socket-Vector3.UP*4.0,Color("c0a17e"))
	var relic := _ocean.signals.red.node as Node3D
	# Face the last landing; shallow lean is around the buried tang, not a rescale.
	relic.rotation=Vector3(deg_to_rad(-3),atan2(end.x-socket.x,end.z-socket.z),deg_to_rad(-7))
	var binding := Node3D.new(); binding.name="ReachableBinding"
	relic.add_child(binding); binding.position=Vector3(0.2,6.4,0.75)
	_ocean.signals.red["interaction"]=binding
	relic.get_node("SignalHalo").position=binding.position
	for child in relic.get_children():
		if child is OmniLight3D: child.position=binding.position; child.light_energy=1.3
	# A single excavation work light rakes the iron. Limited warm bed light
	# makes burial visible; no emissive relic or extra soundtrack.
	var work := SpotLight3D.new(); add_child(work)
	work.position=socket+(end-socket).normalized()*15.0+Vector3.UP*11.0
	work.look_at(socket+Vector3.UP*12.0,Vector3.UP)
	work.light_color=Color("d1b49b"); work.light_energy=7.0; work.spot_range=48; work.spot_angle=42
	var seal_light := OmniLight3D.new(); seal_light.position=socket+Vector3(2.5,3,3)
	seal_light.light_color=Color("bda383"); seal_light.light_energy=4.5; seal_light.omni_range=16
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
	# Start just before the original pressure onset; the 29 s authored impact
	# arrives at 16.36 s. Recovery interrupts the strong body, not its long fade.
	_response.pitch_scale=1.65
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
	for child in find_children("*", "GeometryInstance3D", true, false):
		(child as GeometryInstance3D).visibility_range_end = 195.0

func awaken() -> void:
	if response_count>0: return
	response_count+=1
	response_age=0.0
	ShoreRedSeaState.disturbance_clock=_ocean._clock
	for node in get_parent().get_children():
		if node is MeshInstance3D and node.name.begins_with("GalleryLamp_"):
			_lamp_materials.append(node.material_override)
			_lamp_colors.append(node.material_override.albedo_color)
	_response.play(2.0)
	awakened.emit()

func reset_after_respawn() -> void:
	_response.stop()
	response_age=-1.0
	ShoreRedSeaState.disturbance_clock=-1000.0
	ShoreRedSeaState.rise=0.0
	ShoreRedSeaState.rise_velocity=0.0
	ShoreRedSeaState.agitation=0.0
	for i in _lamp_materials.size(): _lamp_materials[i].albedo_color=_lamp_colors[i]
	for light in get_parent().get_children():
		if light is OmniLight3D: light.light_energy=2.4

func _physics_process(delta: float) -> void:
	if response_age>=0.0: response_age+=delta
	# Tests instantiate the scene below their root, so use the ancestor world.
	var sea := _ocean
	if sea != null:
		_sync_water_surface()
		for light in _lights:
			light.position.y=ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise+2.0
			light.light_energy=2.8+sin(sea._clock*1.1+light.position.x*0.14)*0.35+ShoreRedSeaState.agitation*3.0
	if response_age>=0.0:
		var authored_age := response_age/ShoreExperience.RITUAL_TIME_SCALE
		var dim := 0.16+0.24*smoothstep(3.0,8.0,authored_age)+0.30*ShoreRedSeaState.agitation*pow(0.5+0.5*sin(authored_age*11.3),4.0)
		for i in _lamp_materials.size(): _lamp_materials[i].albedo_color=_lamp_colors[i]*dim
		for light in get_parent().get_children():
			if light is OmniLight3D: light.light_energy=2.4*dim

func _sync_water_surface() -> void:
	# Physics traversal visits the basin before ritual. Publish the final shared
	# state again before drawing, so a faster surface cannot lag by a whole tick.
	if _ocean==null: return
	var material := get_node("RedWater").material_override as ShaderMaterial
	material.set_shader_parameter("sea_clock",_ocean._clock)
	material.set_shader_parameter("disturbance_age",_ocean._clock-ShoreRedSeaState.disturbance_clock if ShoreRedSeaState.disturbance_clock>=0 else -1.0)
	material.set_shader_parameter("rise",ShoreRedSeaState.rise)
	material.set_shader_parameter("agitation",ShoreRedSeaState.agitation)

	preload("res://src/world/water_interface.gd").sync(material,["sea_clock","disturbance_age","rise","agitation"])
