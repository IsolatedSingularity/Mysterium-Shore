class_name ShoreWeatherDirector
extends Node3D

const RAIN_SHADER_PATH := "res://shaders/effects/rain_overlay.gdshader"
const RAIN_DROP_SHADER_PATH := "res://shaders/effects/rain_drop.gdshader"
const WEATHER_CYCLE_SECONDS := 18.0

var _player: Node3D
var _world: Node3D
var _ambience: Node3D
var _environment: Environment
var _rain_particles: GPUParticles3D
var _rain_process_material: ParticleProcessMaterial
var _rain_material: ShaderMaterial
var _overlay_material: ShaderMaterial
var _clock := 10.0
var _chasm_influence := 0.0
var _qa_override := -1.0
var _current_wind := 0.18
var _current_rain := 0.04
var _current_direction := Vector2(-0.82, 0.24).normalized()
var _daylight := 0.18
var _gust := 0.0
var _weather_state := "CALM"


func configure(player: Node3D, world: Node3D, ambience: Node3D, environment: Environment) -> void:
	_player = player
	_world = world
	_ambience = ambience
	_environment = environment
	name = "WeatherDirector"
	_build_spatial_rain()
	_build_screen_accent()


func _process(delta: float) -> void:
	if _player == null:
		return
	_clock += delta
	var profile := weather_profile(_clock)
	_weather_state = String(profile["state"])
	_gust = gust_envelope(_clock)
	var rain_target := float(profile["rain"]) + _gust * float(profile["gust_rain"])
	rain_target += _chasm_influence * 0.38
	if _qa_override >= 0.0:
		rain_target = _qa_override
	rain_target = clampf(rain_target, 0.03, 0.98)
	var wind_target := float(profile["wind"]) + _gust * float(profile["gust_wind"])
	wind_target += _chasm_influence * 0.32
	wind_target = clampf(wind_target, 0.12, 1.0)
	var coastal_angle := -2.86 + sin(_clock * 0.047) * 0.34 + sin(_clock * 0.23) * (0.09 + _gust * 0.18)
	var coastal_direction := Vector2(cos(coastal_angle), sin(coastal_angle))
	var void_direction := Vector2(-0.08 + sin(_clock * 0.21) * 0.08, 1.0).normalized()
	var direction_target := coastal_direction.lerp(void_direction, _chasm_influence * 0.82).normalized()
	var weather_lerp := 1.0 - exp(-delta * 2.8)
	var direction_lerp := 1.0 - exp(-delta * 0.62)
	_current_rain = lerpf(_current_rain, rain_target, weather_lerp)
	_current_wind = lerpf(_current_wind, wind_target, weather_lerp)
	_current_direction = _current_direction.lerp(direction_target, direction_lerp).normalized()
	_apply_weather()


func set_chasm_influence(influence: float) -> void:
	_chasm_influence = clampf(influence, 0.0, 1.0)


func set_qa_rain_override(value: float) -> void:
	_qa_override = value


func set_qa_weather_clock(value: float) -> void:
	_clock = maxf(value, 0.0)


func set_daylight(value: float) -> void:
	_daylight = clampf(value, 0.0, 1.0)


static func gust_envelope(clock: float) -> float:
	var long_pulse := pow(maxf(0.0, sin(clock * TAU / 8.5)), 5.0)
	var short_pulse := pow(maxf(0.0, sin((clock + 1.7) * TAU / 4.1)), 9.0)
	return clampf(long_pulse * 0.78 + short_pulse * 0.42, 0.0, 1.0)


static func weather_profile(clock: float) -> Dictionary:
	var phase := fposmod(clock, WEATHER_CYCLE_SECONDS) / WEATHER_CYCLE_SECONDS
	if phase < 0.25:
		return {"state": "CALM", "rain": 0.015, "wind": 0.14, "gust_rain": 0.03, "gust_wind": 0.10}
	if phase < 0.50:
		var build := smoothstep(0.25, 0.50, phase)
		return {"state": "BUILDING", "rain": lerpf(0.08, 0.58, build), "wind": lerpf(0.28, 0.68, build), "gust_rain": 0.16, "gust_wind": 0.28}
	if phase < 0.75:
		return {"state": "SQUALL", "rain": 0.88, "wind": 0.82, "gust_rain": 0.10, "gust_wind": 0.18}
	var clearing := smoothstep(0.75, 1.0, phase)
	return {"state": "CLEARING", "rain": lerpf(0.62, 0.025, clearing), "wind": lerpf(0.66, 0.16, clearing), "gust_rain": 0.08, "gust_wind": 0.20}


func get_rain_particles() -> GPUParticles3D:
	return _rain_particles


func get_state() -> Dictionary:
	return {"wind_strength": _current_wind, "rain_intensity": _current_rain, "wind_direction": _current_direction, "chasm_influence": _chasm_influence, "daylight": _daylight, "gust": _gust, "weather_state": _weather_state}


func _build_spatial_rain() -> void:
	_rain_particles = GPUParticles3D.new()
	_rain_particles.name = "GustDrivenRain"
	_rain_particles.amount = 1200
	_rain_particles.amount_ratio = 0.32
	_rain_particles.lifetime = 1.18
	_rain_particles.randomness = 0.78
	_rain_particles.preprocess = 1.45
	_rain_particles.emitting = true
	_rain_particles.local_coords = false
	_rain_particles.visibility_aabb = AABB(Vector3(-25.0, -16.0, -25.0), Vector3(50.0, 38.0, 50.0))
	var rain_quad := QuadMesh.new()
	rain_quad.size = Vector2(0.22, 0.92)
	_rain_material = ShaderMaterial.new()
	_rain_material.shader = ShoreResourceCatalog.get_resource(RAIN_DROP_SHADER_PATH) as Shader
	rain_quad.material = _rain_material
	_rain_particles.draw_pass_1 = rain_quad
	_rain_process_material = ParticleProcessMaterial.new()
	_rain_process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	_rain_process_material.emission_box_extents = Vector3(22.0, 11.0, 22.0)
	_rain_process_material.direction = Vector3(-0.45, -1.0, 0.15)
	_rain_process_material.spread = 17.0
	_rain_process_material.particle_flag_align_y = true
	_rain_process_material.initial_velocity_min = 10.0
	_rain_process_material.initial_velocity_max = 16.0
	_rain_process_material.gravity = Vector3(0.0, -1.8, 0.0)
	_rain_process_material.scale_min = 0.48
	_rain_process_material.scale_max = 1.26
	_rain_particles.process_material = _rain_process_material
	add_child(_rain_particles)


func _build_screen_accent() -> void:
	var layer := CanvasLayer.new()
	layer.name = "WeatherOverlayLayer"
	layer.layer = 19
	var overlay := ColorRect.new()
	overlay.name = "RainStreakOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_material = ShaderMaterial.new()
	_overlay_material.shader = ShoreResourceCatalog.get_resource(RAIN_SHADER_PATH) as Shader
	overlay.material = _overlay_material
	layer.add_child(overlay)
	add_child(layer)


func _apply_weather() -> void:
	if _rain_particles != null:
		_rain_particles.global_position = _player.global_position + Vector3(0.0, 8.5, 0.0)
		_rain_particles.amount_ratio = lerpf(0.08, 0.88, _current_rain)
	if _rain_process_material != null:
		var fall_direction := Vector3(_current_direction.x * (0.62 + _current_wind * 1.12), -0.82, _current_direction.y * (0.62 + _current_wind * 1.12)).normalized()
		_rain_process_material.direction = fall_direction
		_rain_process_material.initial_velocity_min = lerpf(8.0, 13.0, _current_wind)
		_rain_process_material.initial_velocity_max = lerpf(12.0, 19.0, _current_wind)
		_rain_process_material.angle_min = -18.0 - _gust * 14.0
		_rain_process_material.angle_max = 18.0 + _gust * 14.0
	if _rain_material != null:
		_rain_material.set_shader_parameter("opacity", lerpf(0.12, 0.42, _current_rain))
		_rain_material.set_shader_parameter("gust", _gust)
	if _overlay_material != null:
		var accent := smoothstep(0.46, 0.92, _current_rain) * 0.42
		_overlay_material.set_shader_parameter("intensity", accent)
		_overlay_material.set_shader_parameter("wind_direction", _current_direction)
		_overlay_material.set_shader_parameter("turbulence", clampf(_chasm_influence * 0.62 + _gust * 0.74, 0.0, 1.0))
	if _environment != null:
		_environment.fog_density = 0.0020 + _current_rain * 0.0032 + (1.0 - _daylight) * 0.0010
		_environment.fog_height = lerpf(7.0, -86.0, _chasm_influence)
		_environment.fog_height_density = 0.008 + _current_rain * 0.010
	if _world != null and _world.has_method("update_weather"):
		_world.update_weather(_current_wind, _current_direction, _current_rain)
	if _ambience != null and _ambience.has_method("update_weather"):
		_ambience.update_weather(_current_wind, _current_rain)
