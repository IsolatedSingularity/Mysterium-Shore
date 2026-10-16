class_name ShoreWeatherDirector
extends Node3D

const RAIN_DROP_SHADER_PATH := "res://shaders/effects/rain_drop.gdshader"
const WEATHER_CYCLE_SECONDS := 18.0
const RED_SEDIMENT_OPACITY := 0.42

var _player: Node3D
var _world: Node3D
var _ambience: Node3D
var _environment: Environment
var _rain_particles: GPUParticles3D
var _rain_process_material: ParticleProcessMaterial
var _rain_material: ShaderMaterial
var _clock := 0.0
var _chasm_influence := 0.0
var _qa_override := -1.0
var _current_wind := 0.65
var _current_rain := 0.78
var _current_direction := Vector2(-0.82, 0.24).normalized()
var _daylight := 0.18
var _gust := 0.0
var _weather_state := "CALM"
var _impacts: MultiMeshInstance3D
var _impact_clock := 0.0
var _impact_spawn_clock := 0.0
var _strikes: MultiMeshInstance3D
var _fog_material: ShaderMaterial
var _motes: GPUParticles3D
var _impact_cursor := 0
var _impact_rng := RandomNumberGenerator.new()


func configure(player: Node3D, world: Node3D, ambience: Node3D, environment: Environment) -> void:
	_player = player
	_world = world
	_ambience = ambience
	_environment = environment
	name = "WeatherDirector"
	_build_spatial_rain()
	_build_surface_impacts()
	_build_fog()
	_build_chasm_motes()
	_apply_weather()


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
	# Height/exposure creates a legible climb into weather. The coast still rains.
	var exposure := smoothstep(4.0,40.0,_player.position.y)
	rain_target = clampf(rain_target,0.42,0.72)+exposure*0.26
	if _qa_override>=0.0: rain_target=_qa_override
	var wind_target := float(profile["wind"]) + _gust * float(profile["gust_wind"])
	wind_target += _chasm_influence * 0.32
	wind_target += exposure*0.28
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


func _physics_process(delta: float) -> void:
	if _player != null:
		_update_surface_impacts(delta)


func _build_surface_impacts() -> void:
	_impact_rng.seed = 73419
	_impacts = MultiMeshInstance3D.new()
	_impacts.name = "RainSurfaceImpacts"
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(0.38, 0.38)
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource("res://shaders/effects/rain_impact.gdshader") as Shader
	mesh.material = material
	batch.mesh = mesh
	batch.instance_count = 96
	batch.visible_instance_count = 96
	_impacts.multimesh = batch
	_impacts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_impacts)
	for i in batch.instance_count:
		batch.set_instance_transform(i, Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO), Vector3.ZERO))
		batch.set_instance_custom_data(i, Color(0, 0, 0, 0))

	_strikes = MultiMeshInstance3D.new()
	_strikes.name = "NearRainStrikes"
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.use_custom_data = true
	drops.instance_count = 96
	for i in 96:
		drops.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),Vector3.ZERO))
	var quad := QuadMesh.new()
	quad.size = Vector2(0.045,0.65)
	var drop_material := ShaderMaterial.new()
	drop_material.shader = ShoreResourceCatalog.get_resource("res://shaders/effects/rain_strike.gdshader") as Shader
	quad.material = drop_material
	drops.mesh = quad
	_strikes.multimesh = drops
	_strikes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_strikes)


func _build_fog() -> void:
	var fog := MeshInstance3D.new()
	fog.name = "CoastalFogVolume"
	var quad := QuadMesh.new()
	quad.size = Vector2(2,2)
	fog.mesh = quad
	_fog_material = ShaderMaterial.new()
	_fog_material.shader = ShoreResourceCatalog.get_resource("res://shaders/effects/coastal_fog.gdshader") as Shader
	_fog_material.render_priority = -100
	fog.material_override = _fog_material
	fog.extra_cull_margin = 16384.0
	fog.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_player.get_node("FirstPersonCamera").add_child(fog)

func _build_chasm_motes() -> void:
	_motes=GPUParticles3D.new()
	_motes.name="ChasmMineralDust"
	_motes.amount=72
	_motes.lifetime=9.0
	_motes.preprocess=9.0
	_motes.local_coords=false
	_motes.visibility_aabb=AABB(Vector3(-18,-12,-18),Vector3(36,24,36))
	var quad := QuadMesh.new()
	quad.size=Vector2(0.055,0.055)
	var mat := StandardMaterial3D.new()
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	mat.albedo_color=Color(0.55,0.48,0.34,0.24)
	quad.material=mat
	_motes.draw_pass_1=quad
	var process := ParticleProcessMaterial.new()
	process.emission_shape=ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents=Vector3(10,6,10)
	process.direction=Vector3(-0.8,0.12,0.5)
	process.spread=38.0
	process.initial_velocity_min=0.3
	process.initial_velocity_max=1.7
	process.gravity=Vector3(0,0.08,0)
	process.scale_min=0.35
	process.scale_max=1.0
	_motes.process_material=process
	add_child(_motes)


func _update_surface_impacts(delta: float) -> void:
	_impact_clock += delta
	_impact_spawn_clock += delta
	(_impacts.multimesh.mesh.material as ShaderMaterial).set_shader_parameter("impact_clock",_impact_clock)
	var drops := _strikes.multimesh.mesh.material as ShaderMaterial
	drops.set_shader_parameter("impact_clock",_impact_clock)
	drops.set_shader_parameter("fall_direction",_rain_process_material.direction)
	if _player.position.y < -24.0: return
	if _impact_spawn_clock < 0.05: return
	_impact_spawn_clock = 0.0
	# One bounded query chooses BOTH the drop endpoint and the splash normal.
	var space := get_world_3d().direct_space_state
	for _i in int(4.0+_current_rain*3.0):
		var p := _player.global_position + Vector3(_impact_rng.randf_range(-7,7),12,_impact_rng.randf_range(-7,7))
		var query := PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*40.0)
		query.exclude = [_player.get_rid()]
		var hit := space.intersect_ray(query)
		var at := Vector3.ZERO
		var normal := Vector3.UP
		var valid := not hit.is_empty()
		if valid:
			at = hit.position
			normal = hit.normal
		var ocean := _world.get_node("Ocean")
		if ocean.has_method("contains_water") and ocean.contains_water(p):
			var sea_y: float = ocean.surface_height(p)
			if (not valid or sea_y>at.y) and sea_y<p.y:
				at = Vector3(p.x,sea_y,p.z)
				normal = Vector3.UP
				valid = true
		var transform := Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),Vector3.ZERO)
		if valid: transform = Transform3D(Basis(Quaternion(Vector3.UP,normal)),at+normal*0.018)
		var data := Color(_impact_clock,0.22 if valid else 0.0,0,0)
		_impacts.multimesh.set_instance_transform(_impact_cursor,transform)
		_impacts.multimesh.set_instance_custom_data(_impact_cursor,data)
		_strikes.multimesh.set_instance_transform(_impact_cursor,transform)
		_strikes.multimesh.set_instance_custom_data(_impact_cursor,data)
		_impact_cursor = (_impact_cursor+1)%96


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
	_rain_particles.amount = 1400
	_rain_particles.amount_ratio = 0.32
	_rain_particles.lifetime = 0.85
	_rain_particles.randomness = 0.78
	_rain_particles.preprocess = 1.45
	_rain_particles.emitting = true
	_rain_particles.local_coords = false
	_rain_particles.visibility_aabb = AABB(Vector3(-25.0, -16.0, -25.0), Vector3(50.0, 38.0, 50.0))
	var rain_quad := QuadMesh.new()
	rain_quad.size = Vector2(0.038, 0.78)
	_rain_material = ShaderMaterial.new()
	_rain_material.shader = ShoreResourceCatalog.get_resource(RAIN_DROP_SHADER_PATH) as Shader
	rain_quad.material = _rain_material
	_rain_particles.draw_pass_1 = rain_quad
	_rain_process_material = ParticleProcessMaterial.new()
	_rain_process_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	_rain_process_material.emission_box_extents = Vector3(11.0, 6.0, 11.0)
	_rain_process_material.direction = Vector3(-0.45, -1.0, 0.15)
	_rain_process_material.spread = 17.0
	_rain_process_material.particle_flag_align_y = true
	_rain_process_material.initial_velocity_min = 10.0
	_rain_process_material.initial_velocity_max = 16.0
	_rain_process_material.gravity = Vector3(0.0, -1.8, 0.0)
	_rain_process_material.scale_min = 0.65
	_rain_process_material.scale_max = 1.15
	_rain_particles.process_material = _rain_process_material
	add_child(_rain_particles)


func _apply_weather() -> void:
	var red_immersion: float=_player.camera_immersion
	if _motes != null:
		_motes.global_position=_player.global_position
		_motes.amount_ratio=smoothstep(5.0,25.0,-_player.position.y)
		(_motes.process_material as ParticleProcessMaterial).direction=Vector3(_current_direction.x,0.12,_current_direction.y)
		# Reuse the sparse world-space motes: parallax and depth occlusion survive
		# camera movement. The original dry/ocean material is restored exactly.
		var mote_material := _motes.draw_pass_1.material as StandardMaterial3D
		mote_material.albedo_color=Color(0.55,0.48,0.34,0.24).lerp(Color(0.62,0.22,0.16,RED_SEDIMENT_OPACITY),red_immersion)
	if _rain_particles != null:
		_rain_particles.global_position = _player.global_position + Vector3(-_current_direction.x * 6.0, 9.0, -_current_direction.y * 6.0)
		_rain_particles.amount_ratio = lerpf(0.08, 0.88, _current_rain)*(1.0-smoothstep(4.0,24.0,-_player.position.y))
	if _rain_process_material != null:
		var fall_direction := Vector3(_current_direction.x * _current_wind * 0.48, -1.0, _current_direction.y * _current_wind * 0.48).normalized()
		_rain_process_material.direction = fall_direction
		_rain_process_material.initial_velocity_min = 24.0
		_rain_process_material.initial_velocity_max = 30.0
		_rain_process_material.angle_min = -18.0 - _gust * 14.0
		_rain_process_material.angle_max = 18.0 + _gust * 14.0
	if _rain_material != null:
		_rain_material.set_shader_parameter("opacity", lerpf(0.24, 0.55, _current_rain))
		_rain_material.set_shader_parameter("fall_direction", _rain_process_material.direction)
	if _environment != null:
		_environment.fog_enabled = false # One world-space atmosphere owns extinction.
		_environment.fog_height = -180.0
		_environment.fog_height_density = 0.008
	if _fog_material != null:
		sync_camera_immersion()
		_fog_material.set_shader_parameter("fog_clock",_clock)
		_fog_material.set_shader_parameter("density",(0.038+_current_rain*0.010)*0.75)
		var color := Color("75868d").lerp(Color("b2bdba"),_daylight)
		_fog_material.set_shader_parameter("fog_color",Vector3(color.r,color.g,color.b))
	if _world != null and _world.has_method("update_weather"):
		_world.update_weather(_current_wind, _current_direction, _current_rain)
	if _ambience != null and _ambience.has_method("update_weather"):
		_ambience.update_weather(_current_wind, _current_rain)

func sync_camera_immersion() -> void:
	if _fog_material==null: return
	_fog_material.set_shader_parameter("camera_submerged",1.0 if _player.camera_water_depth>0.0 else 0.0)
	_fog_material.set_shader_parameter("camera_waterline",_player.camera_waterline)
	# Top water replaces the background fog; both use identical air parameters.
	for path in ["Ocean/ColdSea","Abyss/DescentRoute/RedTidalBasin/RedWater"]:
		var surface := _world.get_node_or_null(path) as MeshInstance3D
		if surface == null: continue
		var material := surface.material_override as ShaderMaterial
		for parameter in ["fog_clock","density","fog_color","camera_submerged","camera_waterline"]:
			material.set_shader_parameter(parameter,_fog_material.get_shader_parameter(parameter))
	var immersion: float=_player.camera_immersion
	_fog_material.set_shader_parameter("red_immersion",immersion)
	_fog_material.set_shader_parameter("red_waterline",_player.camera_waterline)
	if _motes!=null:
		var material := _motes.draw_pass_1.material as StandardMaterial3D
		material.albedo_color=Color(0.55,0.48,0.34,0.24).lerp(Color(0.62,0.22,0.16,RED_SEDIMENT_OPACITY),immersion)
