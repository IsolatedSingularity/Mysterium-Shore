class_name ShoreWeatherDirector
extends Node3D

const RAIN_DROP_SHADER_PATH := "res://shaders/effects/rain_drop.gdshader"
const WEATHER_CYCLE_SECONDS := 210.0 # Mean only; hashed cycle durations vary.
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
var _cover := preload("res://src/systems/rain_exposure.gd").new()
var _exposure := 1.0
var _wetness := 0.65
var _film := 0.35
var _fog_offset := Vector2.ZERO
var _intensity := 1.0
var _foliage: Array[ShaderMaterial] = []
var _wet_materials: Array[ShaderMaterial] = []
var _drip_clock := 0.0
var _pools: Node3D
var _rain_velocity := Vector3(-8.0,-27.0,2.0)
var _rain_surfaces: Array[ShaderMaterial] = []
var _sound_contacts: Dictionary={}
var _sound_interval := 0.0


func configure(player: Node3D, world: Node3D, ambience: Node3D, environment: Environment) -> void:
	_player = player
	_world = world
	_ambience = ambience
	_environment = environment
	name = "WeatherDirector"
	_cover.configure(player)
	_intensity=0.68 if "--atmosphere=conservative" in OS.get_cmdline_user_args() else 1.0
	_build_spatial_rain()
	_build_surface_impacts()
	_rain_surfaces=[_rain_material,_impacts.multimesh.mesh.surface_get_material(0),_strikes.multimesh.mesh.material]
	for material in _rain_surfaces:
		material.set_shader_parameter("rain_waves",PackedVector4Array(ShoreSeaState.WAVES))
	_build_fog()
	_build_chasm_motes()
	_foliage=world.get_node("Props")._foliage_materials
	_wet_materials=preload("res://src/systems/weather_materials.gd").new().configure(world)
	var pools := preload("res://src/systems/rain_accumulation.gd").new()
	add_child(pools);pools.build(world)
	_pools=pools
	_wet_materials.append(pools.material)
	_apply_weather()


func _process(delta: float) -> void:
	if _player == null:
		return
	_clock += delta
	var profile := weather_profile(_clock)
	_weather_state = String(profile["state"])
	_gust = gust_envelope(_clock)
	var rain_target := float(profile["rain"]) + _gust * float(profile["gust_rain"])
	rain_target += _chasm_influence * 0.08
	if _qa_override >= 0.0:
		rain_target = _qa_override
	# Region modifies exposure; actual overhead geometry owns rain shelter.
	var exposure := smoothstep(4.0,40.0,_player.position.y)
	rain_target = clampf((rain_target+exposure*0.08)*_intensity,0.06,0.98)
	if _qa_override>=0.0: rain_target=_qa_override
	var wind_target := float(profile["wind"]) + _gust * float(profile["gust_wind"])
	wind_target += _chasm_influence * 0.08+exposure*0.12
	wind_target *= _intensity
	wind_target = clampf(wind_target, 0.12, 1.0)
	var coastal_angle := -2.86 + sin(_clock * 0.009) * 0.28 + sin(_clock * 0.031) * 0.12
	coastal_angle += _gust*sin(_clock*0.71)*0.18
	var coastal_direction := Vector2(cos(coastal_angle), sin(coastal_angle))
	var void_direction := Vector2(-0.08 + sin(_clock * 0.21) * 0.08, 1.0).normalized()
	var direction_target := coastal_direction.lerp(void_direction, _chasm_influence * 0.12).normalized()
	var weather_lerp := 1.0 - exp(-delta * 2.8)
	var direction_lerp := 1.0 - exp(-delta * 0.62)
	_current_rain = lerpf(_current_rain, rain_target, weather_lerp)
	_current_wind = lerpf(_current_wind, wind_target, weather_lerp)
	_current_direction = _current_direction.lerp(direction_target, direction_lerp).normalized()
	_exposure=lerpf(_exposure,_cover.eye_exposure,1.0-exp(-delta*9.0))
	_wetness=lerpf(_wetness,clampf(_current_rain*1.4,0.35,1.0),1.0-exp(-delta/100.0))
	_film=lerpf(_film,_current_rain,1.0-exp(-delta/12.0))
	_fog_offset+=_current_direction*delta*(0.3+_current_wind*0.55)
	_pools.update_rain(delta,_current_rain,_clock)
	_apply_weather()


func _physics_process(delta: float) -> void:
	if _player != null:
		_cover.rain_direction=_rain_velocity.normalized()
		_cover.update(delta,_player,_current_direction,_current_wind,_world)
		var ocean := _world.get_node("Ocean")
		for material in _rain_surfaces:
			material.set_shader_parameter("rain_sea_clock",ocean._clock)
			material.set_shader_parameter("rain_sea_wind",ocean._wind)
		_update_surface_impacts(delta)
		_update_roof_drips(delta)
		_sound_interval+=delta
		if _sound_interval>=0.25:
			_sound_interval=0.0
			if _ambience.has_method("observe_rain_contacts"):
				_ambience.observe_rain_contacts(_sound_contacts,_clock)
			_sound_contacts.clear()

func _update_roof_drips(delta: float) -> void:
	_drip_clock+=delta
	if _drip_clock<1.3 or not _cover.has_roof or _cover.roof_contact.distance_to(_player.global_position)>8.0: return
	_drip_clock=0.0
	# Find a real nearby lip: one side intersects a roof, the other sees sky.
	var space := get_world_3d().direct_space_state
	var point: Vector3=_player.get_node("FirstPersonCamera").global_position
	var angle := _impact_rng.randf()*TAU
	var outside := point+Vector3(cos(angle),0,sin(angle))*4.0
	var query := PhysicsRayQueryParameters3D.create(outside,outside+Vector3.UP*12.0)
	query.exclude=[_player.get_rid()]
	if not space.intersect_ray(query).is_empty(): return
	var inside := point
	var contact := _cover.roof_contact
	for i in 5:
		var middle := inside.lerp(outside,0.5)
		query.from=middle; query.to=middle+Vector3.UP*12.0
		var hit := space.intersect_ray(query)
		if hit.is_empty(): outside=middle
		else: inside=middle;contact=hit.position
	query.from=Vector3(outside.x,contact.y-0.1,outside.z)
	query.to=query.from+Vector3.DOWN*8.0
	var floor_hit := space.intersect_ray(query)
	if floor_hit.is_empty(): return
	var at: Vector3=floor_hit.position
	var normal: Vector3=floor_hit.normal
	var fall_time := clampf((contact.y-at.y)/27.0,0.02,0.25)
	var data := Color(_impact_clock,fall_time,0.55,0)
	var transform := Transform3D(Basis(Quaternion(Vector3.UP,normal)),at+normal*0.018)
	_impacts.multimesh.set_instance_transform(_impact_cursor,transform)
	_impacts.multimesh.set_instance_custom_data(_impact_cursor,data)
	# A sign bit selects vertical drips in the existing strike pool.
	data.b=-1.0
	_strikes.multimesh.set_instance_transform(_impact_cursor,transform)
	_strikes.multimesh.set_instance_custom_data(_impact_cursor,data)
	_impact_cursor=(_impact_cursor+1)%96


func _build_surface_impacts() -> void:
	_impact_rng.seed = 73419
	_impacts = MultiMeshInstance3D.new()
	_impacts.name = "RainSurfaceImpacts"
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_custom_data = true
	# A ground sheet plus a small upright splash share each pooled contact.
	# Flat rings alone project to less than a pixel at an ordinary walking eye.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for upright in 2:
		for uv in [Vector2(0,0),Vector2(0,1),Vector2(1,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]:
			surface.set_uv(uv)
			surface.set_uv2(Vector2(float(upright),0))
			surface.set_normal(Vector3.UP)
			surface.add_vertex(Vector3((uv.x-0.5)*0.38,0,(uv.y-0.5)*0.38))
	var mesh := surface.commit()
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource("res://shaders/effects/rain_impact.gdshader") as Shader
	mesh.surface_set_material(0,material)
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
	quad.size = Vector2(0.028,0.28)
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
	(_impacts.multimesh.mesh.surface_get_material(0) as ShaderMaterial).set_shader_parameter("impact_clock",_impact_clock)
	var drops := _strikes.multimesh.mesh.material as ShaderMaterial
	drops.set_shader_parameter("impact_clock",_impact_clock)
	drops.set_shader_parameter("fall_direction",_rain_process_material.direction)
	drops.set_shader_parameter("fall_speed",_rain_velocity.length())
	if _impact_spawn_clock < 0.05: return
	_impact_spawn_clock = 0.0
	if _player.camera_water_depth>0.0: return
	# One bounded query chooses BOTH the drop endpoint and the splash normal.
	var space := get_world_3d().direct_space_state
	var eye: Camera3D=_player.get_node("FirstPersonCamera")
	var forward := -eye.global_basis.z
	forward.y=0.0;forward=forward.normalized()
	var right := Vector3(-forward.z,0,forward.x)
	for _i in int(2.0+_current_rain*5.0):
		var fall: Vector3=_rain_process_material.direction
		var target := _player.global_position+forward*_impact_rng.randf_range(1.0,8.5)+right*_impact_rng.randf_range(-4.5,4.5)
		var p := target-fall*12.0
		# Start above local cover. A second bounded upstream query rejects sheltered contacts.
		var query := PhysicsRayQueryParameters3D.create(p,p+fall*40.0)
		query.exclude = [_player.get_rid()]
		var hit := space.intersect_ray(query)
		var at := Vector3.ZERO
		var normal := Vector3.UP
		var valid := not hit.is_empty()
		var surface := "rock"
		var water_kind := 0.0
		if valid:
			at = hit.position
			normal = hit.normal
			surface=String(hit.collider.get_meta("footstep_surface","rock"))
			if surface=="asphalt":
				# The smooth road collision bed overlaps the raised gravel shoulder.
				# Oblique rain can hit that hidden support underneath the visible lip.
				# One bounded local query resolves the upper surface without changing
				# player collision or tolerating buried splashes.
				var upper := PhysicsRayQueryParameters3D.create(at+Vector3.UP*0.12,at-Vector3.UP*0.02)
				upper.exclude=[_player.get_rid()]
				var top := space.intersect_ray(upper)
				if not top.is_empty():
					at=top.position;normal=top.normal
					surface=String(top.collider.get_meta("footstep_surface","rock"))
		var ocean := _world.get_node("Ocean")
		var water_at := at if valid else target
		if ocean.has_method("contains_water") and ocean.contains_water(water_at):
			var sea_y: float = ocean.surface_height(water_at)
			if (not valid or sea_y>at.y) and sea_y<p.y:
				at = Vector3(water_at.x,sea_y,water_at.z)
				normal = Vector3.UP
				valid = true
				surface="water"
				water_kind=2.0
		if valid:
			var cover_query := PhysicsRayQueryParameters3D.create(at+normal*0.06,at-fall*120.0)
			cover_query.exclude=[_player.get_rid()]
			valid=normal.y>0.45 and space.intersect_ray(cover_query).is_empty()
			# The surveyed standing-water level has priority over its solid bed.
			if valid and _pools.contains_surface(at):
				at.y=_pools.level;normal=Vector3.UP;surface="water"
				water_kind=1.0
		if valid:
			if surface=="gravel" and not hit.is_empty() and str(hit.collider.name)=="ShingleShoreCollision" and preload("res://src/world/beach_relief.gd").weight(at)>0.25:
				surface="sand"
			var distance_to_eye:=at.distance_to(eye.global_position)
			if distance_to_eye<10.0:
				var entry: Dictionary=_sound_contacts.get(surface,{"position":at,"distance":distance_to_eye,"count":0})
				entry.count+=1
				if distance_to_eye<float(entry.distance): entry.position=at;entry.distance=distance_to_eye
				_sound_contacts[surface]=entry
		var transform := Transform3D(Basis.IDENTITY.scaled(Vector3.ZERO),Vector3.ZERO)
		if valid: transform = Transform3D(Basis(Quaternion(Vector3.UP,normal)),at+normal*0.018)
		var response: float={"water":1.0,"asphalt":0.82,"metal":0.92,"wood":0.48,"rock":0.64,"gravel":0.36,"grass":0.10,"sand":0.08}.get(surface,0.36)
		var data := Color(_impact_clock,_impact_rng.randf_range(0.12,0.22) if valid else 0.0,response,water_kind)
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
	var broad := pow(maxf(0.0,sin(clock*0.34+sin(clock*0.079)*2.1)),3.0)
	var leading := pow(maxf(0.0,sin(clock*0.71+sin(clock*0.113))),7.0)
	return clampf(broad*0.75+leading*0.25,0.0,1.0)


static func weather_profile(clock: float) -> Dictionary:
	# Each reproducible front lasts 165-255 seconds. Lulls never become sunny weather.
	var remaining := maxf(clock,0.0)
	var cycle := 0
	var duration := 210.0
	while remaining>=duration:
		remaining-=duration
		cycle+=1
		duration=165.0+fposmod(sin(float(cycle)*127.1+71.3)*43758.5453,1.0)*90.0
	var phase := remaining/duration
	var build := smoothstep(0.14,0.48,phase)
	var decay := 1.0-smoothstep(0.62,0.94,phase)
	var front := build*decay
	var state := "LULL" if front<0.12 else ("SQUALL" if front>0.82 else ("BUILDING" if phase<0.5 else "EASING"))
	return {"state":state,"rain":lerpf(0.12,0.84,front),"wind":lerpf(0.20,0.74,front),"gust_rain":lerpf(0.04,0.12,front),"gust_wind":lerpf(0.12,0.25,front)}


func get_rain_particles() -> GPUParticles3D:
	return _rain_particles


func get_state() -> Dictionary:
	return {"wind_strength": _current_wind, "rain_intensity": _current_rain, "wind_direction": _current_direction, "chasm_influence": _chasm_influence, "daylight": _daylight, "gust": _gust, "weather_state": _weather_state,"rain_exposure":_exposure,"wind_exposure":_cover.wind_exposure,"region":_cover.region,"saturation":_wetness,"film":_film,"clock":_clock,"intensity":_intensity,"cover_queries":_cover.queries_last_tick,"rain_velocity":_rain_velocity}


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
	rain_quad.size = Vector2(0.026, 0.38)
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
	# One wind vector drives trajectories, contact rays, shelter and lens arrival.
	var drift := _current_direction*(2.0+_current_wind*12.0+_gust*7.0)
	_rain_velocity=Vector3(drift.x,-27.0,drift.y)
	if _motes != null:
		_motes.global_position=_player.global_position
		_motes.amount_ratio=smoothstep(5.0,25.0,-_player.position.y)
		(_motes.process_material as ParticleProcessMaterial).direction=Vector3(_current_direction.x,0.12,_current_direction.y)
		# Reuse the sparse world-space motes: parallax and depth occlusion survive
		# camera movement. The original dry/ocean material is restored exactly.
		var mote_material := _motes.draw_pass_1.material as StandardMaterial3D
		mote_material.albedo_color=Color(0.55,0.48,0.34,0.24).lerp(Color(0.62,0.22,0.16,RED_SEDIMENT_OPACITY),red_immersion)
	if _rain_particles != null:
		_rain_particles.global_position = _player.global_position + Vector3(-drift.x*0.34,9.0,-drift.y*0.34)
		# Keep exterior rain visible from shelter. Geometry clips individual visible streaks.
		_rain_particles.amount_ratio = _current_rain*0.88
	if _rain_process_material != null:
		var fall_direction := _rain_velocity.normalized()
		_rain_process_material.direction = fall_direction
		_rain_process_material.initial_velocity_min = _rain_velocity.length()*0.90
		_rain_process_material.initial_velocity_max = _rain_velocity.length()*1.10
		# Acceleration bends already airborne drops; direction alone changes births.
		_rain_process_material.gravity=Vector3(drift.x*_gust*0.55,-1.8,drift.y*_gust*0.55)
		_rain_process_material.spread=lerpf(4.0,10.0,_gust)
		_rain_process_material.angle_min=0.0
		_rain_process_material.angle_max=0.0
	if _rain_material != null:
		_rain_material.set_shader_parameter("opacity", lerpf(0.13, 0.38, _current_rain))
		_rain_material.set_shader_parameter("fall_direction", _rain_process_material.direction)
		_rain_material.set_shader_parameter("cover_height",_cover.texture)
		_rain_material.set_shader_parameter("cover_origin",_cover.origin)
	if _environment != null:
		_environment.fog_enabled = false # One world-space atmosphere owns extinction.
		_environment.fog_height = -180.0
		_environment.fog_height_density = 0.008
	if _fog_material != null:
		sync_camera_immersion()
		_fog_material.set_shader_parameter("fog_clock",_clock)
		_fog_material.set_shader_parameter("fog_offset",_fog_offset)
		_fog_material.set_shader_parameter("fog_shelter",1.0-_exposure)
		_fog_material.set_shader_parameter("bank_strength",_intensity*lerpf(0.45,1.0,smoothstep(0.12,0.84,_current_rain)))
		_fog_material.set_shader_parameter("density",lerpf(0.0192125,0.04505,smoothstep(0.12,0.84,_current_rain)))
		var color := Color("75868d").lerp(Color("b2bdba"),_daylight)
		_fog_material.set_shader_parameter("fog_color",Vector3(color.r,color.g,color.b))
	if _world != null and _world.has_method("update_weather"):
		_world.update_weather(_current_wind, _current_direction, _current_rain)
	if _ambience != null and _ambience.has_method("update_weather"):
		_ambience.update_atmosphere(get_state())
	for material in _foliage:
		material.set_shader_parameter("weather_clock",_clock)
		material.set_shader_parameter("gust",_gust)
	for material in _wet_materials:
		material.set_shader_parameter("weather_film",_film)
		material.set_shader_parameter("weather_saturation",_wetness)
		material.set_shader_parameter("weather_clock",_clock)
		material.set_shader_parameter("wet_sky_energy",lerpf(0.075,0.65,_daylight))

func sync_camera_immersion() -> void:
	if _fog_material==null: return
	_fog_material.set_shader_parameter("camera_submerged",1.0 if _player.camera_water_depth>0.0 else 0.0)
	_fog_material.set_shader_parameter("camera_waterline",_player.camera_waterline)
	# Top water replaces the background fog; both use identical air parameters.
	for path in ["Ocean/ColdSea","Abyss/DescentRoute/RedTidalBasin/RedWater"]:
		var surface := _world.get_node_or_null(path) as MeshInstance3D
		if surface == null: continue
		var material := surface.material_override as ShaderMaterial
		for parameter in ["fog_clock","density","fog_color","camera_submerged","camera_waterline","fog_offset","fog_shelter","bank_strength"]:
			material.set_shader_parameter(parameter,_fog_material.get_shader_parameter(parameter))
	var immersion: float=_player.camera_immersion
	_fog_material.set_shader_parameter("red_immersion",immersion)
	_fog_material.set_shader_parameter("red_waterline",_player.camera_waterline)
	if _motes!=null:
		var material := _motes.draw_pass_1.material as StandardMaterial3D
		material.albedo_color=Color(0.55,0.48,0.34,0.24).lerp(Color(0.62,0.22,0.16,RED_SEDIMENT_OPACITY),immersion)
