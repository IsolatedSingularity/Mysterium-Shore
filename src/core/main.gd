extends Node3D

const WorldScript := preload("res://src/world/shore_world.gd")
const PlayerScript := preload("res://src/player/player_controller.gd")
const AmbienceScript := preload("res://src/audio/ambience_director.gd")
const WeatherScript := preload("res://src/systems/weather_director.gd")
const ProgressionScript := preload("res://src/systems/chasm_progression.gd")

const PERFORMANCE_WARMUP_FRAMES := 240
const PERFORMANCE_SAMPLE_FRAMES := 1440
var _last_frame_usec := 0

var _player: Node3D
var _ambience: Node3D
var _world: Node3D
var _weather: ShoreWeatherDirector
var _progression: ShoreChasmProgression
var _environment: Environment
var _moonlight: DirectionalLight3D
var _panorama: ShaderMaterial
var _post_material: ShaderMaterial
var _fade_rect: ColorRect
var _is_respawning := false
var _respawn_tween: Tween
var _cycle_time := 0.0
var _cycle_duration := 48.0
var _performance_enabled := false
var _performance_warmup := 0
var _performance_samples: Array[float] = []
var _arguments: Array[String] = []
var _test_quitting := false
var _qa_daylight := -1.0
var atmosphere_ready := false
var atmosphere_startup_report: Dictionary = {}
var _startup: Node
var _startup_mode: ProcessMode
var _startup_audio: Array = []

func _ready() -> void:
	_startup_mode=process_mode
	process_mode=Node.PROCESS_MODE_DISABLED
	if FileAccess.file_exists("res://build_identity.json"):
		print("BUILD_IDENTITY ",FileAccess.get_file_as_string("res://build_identity.json"))
	_arguments = preload("res://src/systems/developer_state.gd").collect_arguments()
	if "--raster=360" in _arguments: get_window().content_scale_size=Vector2i(640,360)
	_setup_lighting_and_environment()
	_world = WorldScript.new()
	_world.name = "ShoreWorld"
	_world.abyss_fall.connect(_on_abyss_fall)
	add_child(_world)
	_player = PlayerScript.new()
	_player.name = "Player"
	_player.position = Vector3(_world.road_center(-31.0) - 0.8, 1.08, -31.0)
	_player.rotation.y = PI
	add_child(_player)
	_player.debug_respawn_requested.connect(_debug_respawn)
	_player.debug_chasm_requested.connect(_debug_respawn.bind(true))
	_ambience = AmbienceScript.new()
	_ambience.name = "Ambience"
	add_child(_ambience)
	_setup_postprocessing()
	_weather = WeatherScript.new()
	add_child(_weather)
	_weather.configure(_player, _world, _ambience, _environment)
	_progression = ProgressionScript.new()
	add_child(_progression)
	_progression.configure(_player, _world, _ambience, _weather, _post_material)
	_setup_control_hints()
	var exploration := preload("res://src/systems/shore_exploration.gd").new()
	add_child(exploration)
	exploration.configure(_player,_world.get_node("Ocean"))
	var ritual := preload("res://src/systems/shore_ritual.gd").new()
	add_child(ritual)
	ritual.configure(self)
	var industrial_audio := preload("res://src/audio/industrial_acoustics.gd").new()
	add_child(industrial_audio); industrial_audio.configure(self)
	var developer := preload("res://src/systems/developer_state.gd").new()
	add_child(developer); developer.configure(self)
	# play() after ENTER_TREE can bypass automatic pause in Godot 4.7.1.
	for voice in find_children("*","AudioStreamPlayer",true,false)+find_children("*","AudioStreamPlayer3D",true,false):
		_startup_audio.append([voice,voice.stream_paused])
		voice.stream_paused=true
	_start_atmosphere.call_deferred()

func _start_atmosphere() -> void:
	if _test_quitting or not is_inside_tree():return
	_startup=preload("res://src/systems/atmosphere_warmup.gd").new()
	_startup.name="AtmosphereStartup"
	_startup.game=self;_startup.previous_mode=_startup_mode
	_startup.completed.connect(_atmosphere_completed)
	add_child(_startup)

func _atmosphere_completed(success: bool) -> void:
	atmosphere_startup_report=_startup.report.duplicate(true)
	_startup=null
	if _test_quitting:return
	if not success:
		push_error("Atmosphere startup failed: "+str(atmosphere_startup_report.get("reason")))
		_quit_cleanly(2);return
	RenderingServer.frame_pre_draw.connect(_sync_camera_presentation)
	atmosphere_ready=true
	_configure_qa_modes()
	_handle_smoke_test()
	_handle_qa_capture()

func _sync_camera_presentation() -> void:
	if _player==null or _post_material==null: return
	_player.update_camera_water_state()
	_post_material.set_shader_parameter("underwater_depth",_player.camera_water_depth)
	_post_material.set_shader_parameter("red_water",1.0 if _player.camera_red_region else 0.0)
	_post_material.set_shader_parameter("camera_immersion",_player.camera_immersion)
	_post_material.set_shader_parameter("chasm_depth",ShoreExperience.chasm_depth_at(_player.get_node("FirstPersonCamera").global_position))
	_weather.sync_camera_immersion()

func _process(delta: float) -> void:
	if _player == null: return
	_cycle_time += delta * (8.0 if Input.is_physical_key_pressed(KEY_T) else 1.0)
	var phase := fmod(_cycle_time, _cycle_duration) / _cycle_duration
	var daylight := _qa_daylight if _qa_daylight >= 0.0 else opening_daylight(_cycle_time)
	var attention := smoothstep(0.62,1.0,_progression.get_influence()) if _progression != null else 0.0
	var approach := smoothstep(72.0,143.0,_player.position.z)
	daylight *= lerpf(1.0,0.3,approach)
	daylight *= lerpf(1.0,0.5,attention)
	if _post_material != null:
		_post_material.set_shader_parameter("underwater_depth",_player.underwater_depth)
		_post_material.set_shader_parameter("red_water",1.0 if _player.is_in_red_water else 0.0)
		_post_material.set_shader_parameter("attention_pulse",_player.attention_pulse)
	var darkness := 1.0 - daylight
	var twilight := pow(maxf(0.0, 1.0 - absf(daylight - 0.38) / 0.31), 2.0)
	if _panorama != null:
		_panorama.set_shader_parameter("energy",lerpf(0.075,0.65,daylight))
		_panorama.set_shader_parameter("attention",attention)
	if _environment != null:
		_environment.ambient_light_color = Color("546584").lerp(Color("8497a0"), daylight)
		_environment.ambient_light_energy = lerpf(0.28, 0.85, daylight)
		_environment.fog_light_energy = lerpf(0.50, 0.85, daylight)
		_environment.fog_light_color = Color("34435d").lerp(Color("82959d"), daylight)
	if _moonlight != null:
		_moonlight.light_color = Color("8ca7b8").lerp(Color("f3e6cf"), daylight).lerp(Color("d98c67"), twilight * 0.48)
		_moonlight.light_energy = lerpf(0.42, 1.12, daylight)
		_moonlight.look_at(Vector3(9000,-4000,3500))
	if _weather != null:
		_weather.set_daylight(daylight)
	if _world != null:
		_world.update_daylight(daylight)
	if _ambience != null and _ambience.has_method("update_time_factor"):
		_ambience.update_time_factor(darkness)
	_update_performance_test(delta)

static func opening_daylight(seconds: float) -> float:
	var pulse := 0.10 + pow(0.5 + sin(seconds * 0.43) * 0.5, 2.0) * 0.12
	return lerpf(0.85, pulse, smoothstep(1.5, 9.0, seconds))

static func daylight_for_phase(phase: float) -> float:
	var solar_height := sin((wrapf(phase, 0.0, 1.0) - 0.25) * TAU) * 0.5 + 0.5
	return smoothstep(0.08, 0.88, solar_height)

func get_daylight_for_qa() -> float:
	return opening_daylight(_cycle_time)

func _setup_lighting_and_environment() -> void:
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_panorama = ShaderMaterial.new()
	_panorama.shader=ShoreResourceCatalog.get_resource("res://shaders/environment/storm_sky.gdshader") as Shader
	_panorama.set_shader_parameter("panorama",ShoreResourceCatalog.get_resource("res://assets/sky/cannon_1k.hdr"))
	_panorama.set_shader_parameter("energy",0.56)
	sky.sky_material = _panorama
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL
	sky.radiance_size = Sky.RADIANCE_SIZE_64
	_environment.sky = sky
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = Color("687c88")
	_environment.ambient_light_energy = 0.88
	_environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_environment.tonemap_exposure = 1.02
	_environment.tonemap_white = 1.38
	_environment.fog_enabled = true
	_environment.fog_light_color = Color("607887")
	_environment.fog_light_energy = 0.72
	_environment.fog_density = 0.006
	_environment.fog_height = 8.0
	_environment.fog_height_density = 0.026
	_environment.fog_sky_affect = 0.72
	var world_environment := WorldEnvironment.new()
	world_environment.name = "WorldEnvironment"
	world_environment.environment = _environment
	add_child(world_environment)
	_moonlight = DirectionalLight3D.new()
	_moonlight.name = "PredawnMoonlight"
	_moonlight.light_color = Color("9db5c4")
	_moonlight.light_energy = 0.92
	_moonlight.light_specular = 0.28
	_moonlight.rotation_degrees = Vector3(-48.0, -37.0, 0.0)
	_moonlight.shadow_enabled = true
	_moonlight.directional_shadow_max_distance = 42.0
	_moonlight.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(_moonlight)
	var moon := MeshInstance3D.new()
	moon.name = "Moon"
	var disc := QuadMesh.new()
	disc.size = Vector2(620, 620)
	moon.mesh = disc
	moon.position = Vector3(-9000, 4000, -3500)
	var moon_material := ShaderMaterial.new()
	moon_material.shader = load("res://shaders/effects/moon.gdshader")
	moon.material_override = moon_material
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(moon)
	moon.look_at(Vector3.ZERO)

func _setup_postprocessing() -> void:
	var layer := CanvasLayer.new()
	layer.name = "PostProcessLayer"
	layer.layer = 20
	var back_buffer := BackBufferCopy.new()
	back_buffer.name = "BackBuffer"
	back_buffer.copy_mode = BackBufferCopy.COPY_MODE_VIEWPORT
	layer.add_child(back_buffer)
	var treatment := ColorRect.new()
	treatment.name = "PS1ScreenTreatment"
	treatment.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	treatment.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_post_material = ShaderMaterial.new()
	_post_material.shader = ShoreResourceCatalog.get_resource("res://shaders/post/postprocess.gdshader") as Shader
	treatment.material = _post_material
	layer.add_child(treatment)
	add_child(layer)
	var lens_rain := preload("res://src/systems/lens_rain.gd").new()
	lens_rain.name = "LensRain"
	lens_rain.configure(_post_material)
	add_child(lens_rain)

func _setup_control_hints() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUDLayer"
	layer.layer = 21
	var label := Label.new()
	label.name = "ControlHint"
	label.text = "WASD move  SHIFT run  SPACE jump/swim  E use  F8 detail  R reset"
	var font := ShoreResourceCatalog.get_resource("res://assets/fonts/SpaceGrotesk.ttf") as Font
	if font != null:
		label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_color", Color(0.68, 0.77, 0.82, 0.62))
	label.add_theme_color_override("font_shadow_color", Color(0.01, 0.02, 0.03, 0.75))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.position = Vector2(24.0, get_viewport().get_visible_rect().size.y - 30.0)
	layer.add_child(label)
	_fade_rect = ColorRect.new()
	_fade_rect.name = "RespawnFade"
	_fade_rect.color = Color(0, 0, 0, 0)
	_fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade_rect)
	add_child(layer)
	var tween := create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(label, "modulate:a", 0.0, 3.0)
	tween.finished.connect(func():
		if is_instance_valid(label): label.queue_free()
	)

func _on_abyss_fall(body: Node3D) -> void:
	if body != _player or _is_respawning:
		return
	_is_respawning = true
	if _ambience != null and _ambience.has_method("play_abyss_fall_cue"):
		_ambience.play_abyss_fall_cue()
	_player.set_physics_process(false)
	_respawn_tween = create_tween()
	_respawn_tween.tween_property(_fade_rect, "color:a", 1.0, 0.82)
	_respawn_tween.tween_callback(func():
		get_node("ShoreRitual").reset_effects()
		_world.get_node("Abyss/DescentRoute/RedTidalBasin").reset_after_respawn()
		_ambience.get_node("ContextScore").reset()
		_progression.force_influence_for_qa(0.0)
		_player.reset_to_spawn()
		get_node("ShoreExploration").reset_presentation()
		_player.set_physics_process(true)
	)
	_respawn_tween.tween_property(_fade_rect, "color:a", 0.0, 1.45)
	_respawn_tween.tween_callback(func():
		_is_respawning = false
		get_node("ShoreRitual").reveal_aftermath(true)
	)

func _debug_respawn(to_chasm := false) -> void:
	if _respawn_tween != null and _respawn_tween.is_valid():
		_respawn_tween.kill()
	_is_respawning = false
	_fade_rect.color.a = 0.0
	get_node("ShoreRitual").reset_effects()
	get_node("ShoreRitual").reveal_aftermath(false)
	_player.reset_to_spawn()
	get_node("ShoreExploration").reset_presentation()
	_player.set_physics_process(true)
	_progression.force_influence_for_qa(0.0)
	var score := _ambience.get_node_or_null("ContextScore")
	if score != null: score.reset()
	_world.get_node("Abyss/DescentRoute/RedTidalBasin").reset_after_respawn()
	if to_chasm:
		# Use the gallery floor and capsule clearance; failure retains R spawn.
		var route: PackedVector3Array = _world.get_node("Abyss/DescentRoute").route_points
		var query := PhysicsRayQueryParameters3D.create(route[0]+Vector3.UP*2.0,route[0]-Vector3.UP*2.0,0xFFFFFFFF,[_player.get_rid()])
		var floor_hit := get_world_3d().direct_space_state.intersect_ray(query)
		if not floor_hit.is_empty() and floor_hit.normal.y>0.9:
			var clearance: float = _player.get_node("PlayerCollider").shape.height*0.5+_player.safe_margin
			_player.global_position = floor_hit.position+Vector3.UP*clearance
			var heading := route[1]-route[0]
			_player.rotation.y = atan2(-heading.x,-heading.z)
		else:
			push_warning("Chasm debug arrival has no safe floor; returned to spawn")


func _configure_qa_modes() -> void:
	if "--review-hydra" in _arguments or "--verify-hydra" in _arguments:
		preload("res://src/systems/hydra_playtest.gd").start(self,"--verify-hydra" in _arguments)
	var forced_influence := -1.0
	var reframe_watching_lighthouse := false
	if "--review-drowned-chamber" in _arguments:
		# Live local review entry. Normal mouse, controller, clocks and original
		# road recovery remain active; this is not a frozen capture camera.
		var basin := _world.get_node("Abyss/DescentRoute/RedTidalBasin")
		_player.position=basin.approach[0]+Vector3.UP*0.84
		var offset: Vector3=basin.approach[-1]+Vector3.UP*15-_player.get_node("FirstPersonCamera").global_position
		_player.rotation.y=atan2(-offset.x,-offset.z)
		_player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())
	if "--performance-test" in _arguments:
		_performance_enabled = true
		_performance_warmup = PERFORMANCE_WARMUP_FRAMES
	if "--performance-no-shadows" in _arguments:
		_moonlight.shadow_enabled = false
	if "--performance-baseline" in _arguments:
		_world.visible = false
		_weather.visible = false
		get_node("PostProcessLayer").visible = false
	if "--capture-rain-low" in _arguments:
		_weather.set_qa_rain_override(0.14)
	elif "--capture-rain-gust" in _arguments:
		_weather.set_qa_rain_override(0.92)
	if "--capture-weather-calm" in _arguments:
		_weather.set_qa_weather_clock(1.0)
	elif "--capture-weather-squall" in _arguments:
		_weather.set_qa_weather_clock(10.0)
	if "--capture-day" in _arguments:
		_qa_daylight = 0.85
	elif "--capture-night" in _arguments:
		_qa_daylight = 0.12
	if "--capture-abyss" in _arguments or "--capture-abyss-lip" in _arguments:
		_frame_target(Vector3(_world.road_center(141.0), 0.82, 141.0), Vector3(_world.road_center(211.0), -58.0, 250.0))
		forced_influence = 1.0
	elif "--capture-descent" in _arguments:
		var abyss := _world.get_node("Abyss") as ShoreAbyss
		_frame_target(abyss.route_point(0.65)+Vector3.UP*0.85,abyss.route_point(0.70)+Vector3.UP)
		forced_influence = 1.0
	elif "--capture-abyss-far" in _arguments:
		_frame_target(Vector3(_world.road_center(76.0), 1.08, 76.0), Vector3(_world.road_center(150.0), -5.0, 150.0))
		forced_influence = ProgressionScript.influence_for_z(76.0)
	elif "--capture-abyss-mid" in _arguments:
		_frame_target(Vector3(_world.road_center(111.0), 1.08, 111.0), Vector3(_world.road_center(165.0), -18.0, 165.0))
		forced_influence = ProgressionScript.influence_for_z(111.0)
	elif "--capture-lighthouse-watch" in _arguments:
		_frame_target(Vector3(_world.road_center(139.0), 0.82, 139.0), _world.get_lighthouse_target())
		forced_influence = 1.0
		reframe_watching_lighthouse = true
	elif "--capture-trees-watch" in _arguments:
		var witness := _world.get_node("Props/ForestWitness") as Node3D
		var eye := witness.position+Vector3(-12,0,-12)
		eye.y=ShoreGeometry.coast_height(eye.x-_world.road_center(eye.z),eye.z)+0.85
		_frame_target(eye,witness.position+Vector3.UP*7)
		forced_influence = 1.0
	elif "--capture-finale" in _arguments:
		get_node("ShoreRitual").set_physics_process(false)
		_world.get_node("LighthouseLandmark").finale_pressure=1.0
		ShoreRedSeaState.rise=ShoreExperience.FLOOD_RISE_METRES
		ShoreRedSeaState.agitation=1.0
		_frame_target(Vector3(60,-98,245),Vector3(0,50,196))
		forced_influence=1.0
	elif "--capture-aftermath" in _arguments:
		_world.get_node("LighthouseLandmark").persistent_red=true
		_world.get_node("LighthouseLandmark")._aftermath.age=30.0
		_frame_target(Vector3(0,1,40),Vector3(-1000,450,400))
	elif "--capture-lighthouse" in _arguments:
		_frame_target(Vector3(_world.road_center(-10.0) - 1.2, 1.08, -10.0), _world.get_lighthouse_target())
	elif "--capture-beach" in _arguments:
		_frame_target(Vector3(_world.road_center(18.0) - 0.8, 2.7, 18.0), Vector3(_world.road_center(28.0) - 25.0, -3.2, 28.0))
	elif "--capture-switchback" in _arguments:
		_frame_target(Vector3(13.58,3.453634,84),Vector3(19.11672,5.181457,94))
	elif "--capture-switchback-turn" in _arguments:
		_frame_target(Vector3(17.41672,5.331457,94),Vector3(23.58,13.01282,84))
	elif "--capture-buoy" in _arguments:
		_frame_target(Vector3(-25,-0.6,-48),Vector3(-78,3,-60))
	elif "--capture-coast-buoy" in _arguments:
		_frame_target(Vector3(_world.road_center(-28),0.85,-28),Vector3(-78,4,-60))
	elif "--capture-boat" in _arguments:
		_frame_target(Vector3(-69,-2.7,48),Vector3(-74,-2.6,54))
	elif "--capture-red-sea" in _arguments:
		_frame_target(Vector3(0,ShoreRedSeaState.LEVEL-0.1,196),Vector3(0,ShoreRedSeaState.LEVEL,250))
	elif "--capture-sump" in _arguments:
		_frame_target(Vector3(8,-111,188),Vector3(6,-114,199))
	elif "--capture-moon" in _arguments:
		_frame_target(Vector3(-18.0,-1.7,28.0),Vector3(-9000,1400,-3500))
	elif "--capture-car-sedan" in _arguments:
		_frame_target(Vector3(_world.road_center(-23.0) - 1.2, 1.08, -23.0), Vector3(_world.road_center(-14.0) - 2.75, 0.9, -14.0))
	elif "--capture-car-wagon" in _arguments:
		_frame_target(Vector3(_world.road_center(47.0) + 0.8, 1.08, 47.0), Vector3(_world.road_center(58.0) + 2.15, 0.9, 58.0))
	elif "--capture-car-burned" in _arguments:
		_frame_target(Vector3(_world.road_center(13.0) - 0.8, 1.08, 13.0), Vector3(_world.road_center(24.0) - 2.9, 0.9, 24.0))
	if forced_influence >= 0.0:
		_progression.force_influence_for_qa(forced_influence)
	if reframe_watching_lighthouse:
		_frame_target(Vector3(_world.road_center(139.0), 0.82, 139.0), _world.get_lighthouse_target())
func _frame_target(position: Vector3, target: Vector3) -> void:
	_player.set_physics_process(false)
	_player.position = position
	_player.rotation = Vector3.ZERO
	var offset := target - position
	_player.rotation.y = atan2(-offset.x, -offset.z)
	var camera := _player.find_child("FirstPersonCamera", true, false) as Camera3D
	if camera != null:
		camera.rotation.x = clampf(atan2(offset.y, Vector2(offset.x, offset.z).length()), -1.52, 1.52)


func _handle_smoke_test() -> void:
	if "--smoke-test" not in _arguments and "--test" not in _arguments:
		return
	for _frame in 45:
		await get_tree().process_frame
	var player_body := _player as CharacterBody3D
	var required := ["Terrain", "Ocean", "Props", "Abyss", "LighthouseLandmark", "ColdSea", "ExcavatedThroat", "ContinuousGallery", "ColossalLighthouseTower", "GustDrivenRain"]
	for node_name in required:
		if find_child(node_name, true, false) == null:
			_smoke_fail("required node missing: " + node_name)
			return
	if player_body == null or not player_body.is_on_floor():
		_smoke_fail("player not grounded")
		return
	var stats: Dictionary = _world.get_resource_cache_stats()
	for path in (stats.get("load_counts", {}) as Dictionary):
		if int((stats.get("load_counts", {}) as Dictionary)[path]) != 1:
			_smoke_fail("resource loaded more than once: " + String(path))
			return
	print("SMOKE_PASS player=grounded systems=5 resource_cache=" + str(stats.get("resource_count", 0)))
	await _quit_cleanly(0)


func _smoke_fail(message: String) -> void:
	push_error("SMOKE_FAIL " + message)
	_quit_cleanly(2)


func _handle_qa_capture() -> void:
	var capture_path := ""
	for argument in _arguments:
		if argument.begins_with("--capture="):
			capture_path = argument.trim_prefix("--capture=")
	if capture_path.is_empty():
		return
	for _frame in 90:
		await get_tree().process_frame
	if OS.has_feature("headless") or DisplayServer.get_name().to_lower() == "headless":
		push_error("CAPTURE_FAIL path=" + capture_path + " error=headless renderer has no readable viewport")
		await _quit_cleanly(2)
		return
	var viewport_texture: Texture2D = get_viewport().get_texture()
	if viewport_texture == null:
		push_error("CAPTURE_FAIL path=" + capture_path + " error=viewport texture unavailable")
		await _quit_cleanly(2)
		return
	var image := viewport_texture.get_image()
	if image == null or image.is_empty():
		push_error("CAPTURE_FAIL path=" + capture_path + " error=viewport image unavailable")
		await _quit_cleanly(2)
		return
	var absolute_path := ProjectSettings.globalize_path(capture_path)
	DirAccess.make_dir_recursive_absolute(absolute_path.get_base_dir())
	var error := image.save_png(absolute_path)
	if error != OK:
		push_error("CAPTURE_FAIL path=" + capture_path + " error=" + str(error))
		await _quit_cleanly(2)
		return
	print("CAPTURE_PASS path=" + capture_path)
	await _quit_cleanly(0)


func _quit_cleanly(exit_code: int) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _test_quitting:
		return
	_test_quitting = true
	if is_instance_valid(_startup):_startup.cancel()
	for tween in get_tree().get_processed_tweens():
		tween.kill()
	for child in get_children():
		child.process_mode = Node.PROCESS_MODE_DISABLED
	# QA runs should not leave the audio graph and dynamically-built world alive
	# long enough to report false-positive leaks at process shutdown.
	for node in find_children("*", "AudioStreamPlayer", true, false):
		var audio := node as AudioStreamPlayer
		audio.stop()
		audio.stream = null
	for node in find_children("*", "AudioStreamPlayer3D", true, false):
		var spatial_audio := node as AudioStreamPlayer3D
		spatial_audio.stop()
		spatial_audio.stream = null
	# Playback releases cross the audio-thread boundary; render frames alone may
	# finish too quickly to drain them on high-refresh machines.
	var drain_until := Time.get_ticks_msec() + 300
	while Time.get_ticks_msec() < drain_until:
		await get_tree().process_frame
		OS.delay_msec(5)
	for child in get_children():
		child.process_mode = Node.PROCESS_MODE_DISABLED
		child.queue_free()
	_world = null
	_player = null
	_ambience = null
	_weather = null
	_progression = null
	_post_material = null
	_environment = null
	_moonlight = null
	_panorama = null
	_fade_rect = null
	for _frame in 30:
		await get_tree().process_frame
	ShoreResourceCatalog.clear_for_tests()
	get_tree().quit(exit_code)


func _update_performance_test(_delta: float) -> void:
	if not _performance_enabled:
		return
	var now := Time.get_ticks_usec()
	var elapsed_ms := float(now - _last_frame_usec) / 1000.0
	_last_frame_usec = now
	if _performance_warmup > 0:
		_performance_warmup -= 1
		return
	_performance_samples.append(elapsed_ms)
	if _performance_samples.size() < PERFORMANCE_SAMPLE_FRAMES:
		return
	var sorted := _performance_samples.duplicate()
	sorted.sort()
	var total := 0.0
	for sample in sorted: total += sample
	var p95_index := clampi(int(ceil(float(sorted.size()) * 0.95)) - 1, 0, sorted.size() - 1)
	var stats: Dictionary = _world.get_resource_cache_stats()
	_performance_enabled = false
	var meets_minimum: bool = sorted[p95_index] <= 1000.0 / 60.0
	print("PERF_%s frames=%d avg_ms=%.2f p95_ms=%.2f max_ms=%.2f target_144=%s draw_calls=%d rendered_objects=%d cached_resources=%d internal=%s window=%s" % ["PASS" if meets_minimum else "FAIL", sorted.size(), total / sorted.size(), sorted[p95_index], sorted[-1], str(sorted[p95_index] <= 1000.0 / 144.0), int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)), int(stats.get("resource_count", 0)), str(get_viewport().get_visible_rect().size), str(DisplayServer.window_get_size())])
	_quit_cleanly(0 if meets_minimum else 2)
