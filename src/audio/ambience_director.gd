class_name MysteriumAmbience
extends Node3D

## Field recordings establish place; authored SuperCollider cues follow context.
const RAIN_PATH := "res://assets/audio/weather/rain_field.ogg"
const SIREN_PATH := "res://assets/audio/maritime/civil_defense_siren.ogg"
const HYDRA_VOICE_PATHS := [
	"res://assets/audio/aftermath/performance_voice_0.wav", "res://assets/audio/aftermath/performance_voice_1.wav",
	"res://assets/audio/aftermath/performance_voice_2.wav", "res://assets/audio/aftermath/performance_voice_3.wav",
	"res://assets/audio/aftermath/performance_voice_4.wav", "res://assets/audio/aftermath/performance_voice_5.wav",
	"res://assets/audio/aftermath/performance_voice_6.wav", "res://assets/audio/aftermath/performance_voice_7.wav",
]
var _rain: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _surf: AudioStreamPlayer3D
var _siren: AudioStreamPlayer3D
var _surf_voices: Array[AudioStreamPlayer3D] = []
var _acoustic_clock := 0.0
var _siren_obstruction := 0.0
var _siren_obstruction_target := 0.0
var _coast_enclosure := 0.0
var _siren_filter: AudioEffectLowPassFilter
var _siren_room: AudioEffectReverb
var _metal: AudioStreamPlayer3D
var _rail_sites: Array[Vector3]=[]
var _clock := 0.0
var _next_siren := 7.0
var _siren_age := -1.0
var _siren_count := 0
var _next_metal := 17.0
var _influence := 0.0
var _darkness := 0.0
var _rain_intensity := 0.78
var _alarm: AudioStreamPlayer3D
var _alarm_age := -1.0
var _alarm_armed := true
var _alarm_count := 0
var _shelter := 0.0
var _bed_gain: AudioEffectAmplify
var _score: Node
var _water_filter: AudioEffectLowPassFilter
var _underwater: AudioStreamPlayer
var _warning_until := 0.0
var _ritual_age := -1.0
var _hill_hush := -1.0
var _hill_noticed := false
var _aftermath_hum: AudioStreamPlayer3D
var _aftermath_stress: AudioStreamPlayer3D
var _aftermath_gain := 0.0
var _hydra_voices: Array[AudioStreamPlayer3D]=[]
var _ritual_siren_started := false
var _vocals := preload("res://src/audio/hydra_vocals.gd").new()
var _interference := preload("res://src/audio/hydra_interference.gd").new()
var _flood_flow: AudioStreamPlayer
var _weather_state: Dictionary = {}
var _wind_filter: AudioEffectLowPassFilter
var _rain_filter: AudioEffectLowPassFilter
var _foliage_wind := preload("res://src/audio/foliage_wind.gd").new()
var _weather_contacts := preload("res://src/audio/weather_contacts.gd").new()

func _ready() -> void:
	_build_buses()
	_interference.build(self)
	# Read the lighthouse event after its process_priority=10 update.
	process_priority=20
	_aftermath_hum=_spatial("AftermathStructure","res://assets/audio/aftermath/structural_hum.wav",Vector3.ZERO,-80,1,"Hollow",true)
	_aftermath_stress=_spatial("AftermathStress","res://assets/audio/aftermath/structural_stress.wav",Vector3.ZERO,-80,1,"Hollow",true)
	for source in [_aftermath_hum,_aftermath_stress]:
		# Imported QOA bytes are not PCM frames. Keep the whole decoded loop.
		source.stream.loop_end=roundi(source.stream.get_length()*source.stream.mix_rate)
		source.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
		source.max_distance=0
		source.max_db=0
		source.panning_strength=0.45
		source.attenuation_filter_cutoff_hz=12000
		source.stop()
	for voice in 8:
		var source := _spatial("HydraMurmur%d"%voice,HYDRA_VOICE_PATHS[voice],Vector3.ZERO,-80,1,"Hollow",true)
		source.stream.loop_end=roundi(source.stream.get_length()*source.stream.mix_rate)
		source.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
		source.max_distance=0; source.max_db=0
		source.panning_strength=0.75
		source.attenuation_filter_cutoff_hz=2200
		source.stop()
		if voice%4>=2: source.stream.loop_mode=AudioStreamWAV.LOOP_DISABLED
		_hydra_voices.append(source)
	_weather_contacts.build(self)
	_foliage_wind.build(self)
	_rain = _global("ForegroundRain", RAIN_PATH, -10.0, "Rain")
	_underwater = _global("SubmergedBubbles","res://assets/audio/maritime/ritual/underwater.wav",-70.0,"WaterBody")
	_flood_flow = _global("FloodPressure","res://assets/audio/abyss/water_belches.wav",-80.0,"WaterBody")
	_wind = _global("CoastalWind", "res://assets/audio/ambience/wind.ogg", -24.0, "Wind")
	_surf = _spatial("ShoreWash", "res://assets/audio/ambience/shore.mp3", Vector3(-30,-3,25), -13.0, 70.0, "Shore", true)
	# Preserve spatial falloff without amplifying a swimmer's nearby wash above
	# the weather bed's headroom (unit_size otherwise boosts close listeners).
	_surf.max_db=-12.0
	var contacts: Array=get_parent().get_node("ShoreWorld/Ocean/CoastalContacts").contacts
	for i in contacts.size():
		var voice := _surf if i==0 else _spatial("ShoreWash%d"%i,"res://assets/audio/ambience/shore.mp3",contacts[i].position,-22.0,14.0,"Shore",true)
		voice.position=contacts[i].position; voice.unit_size=14.0; voice.max_distance=100.0
		voice.max_db=-12.0; voice.panning_strength=0.65
		voice.play(fmod(float(i)*3.71,voice.stream.get_length()))
		_surf_voices.append(voice)
	_siren = _spatial("DistantCivilDefence", SIREN_PATH, Vector3(-250,40,650), -60.0, 600.0, "Maritime", false)
	_metal = _spatial("LooseGuardrail", "res://assets/audio/vehicles/engine_tick.wav", Vector3(-6,1,28), -26.0, 24.0, "Hollow", false)
	for rail in get_parent().get_node("ShoreWorld/Terrain").get_children():
		if rail is MeshInstance3D and str(rail.name).begins_with("WeatheredRail"):
			_rail_sites.append(rail.to_global(rail.get_aabb().get_center()))
	_score = preload("res://src/audio/context_score.gd").new()
	add_child(_score)
	_score.configure(get_parent().get_node("Player"),self)
	_alarm = AudioStreamPlayer3D.new()
	_alarm.name = "ApproachCarAlarm"
	_alarm.stream = _stream("res://assets/audio/vehicles/recorded_car_alarm.wav",true)
	_alarm.position = Vector3(6.5,0.8,58)
	_alarm.bus = "Hollow"
	_alarm.unit_size = 10.0
	_alarm.max_distance = 70.0
	_alarm.volume_db = -20.0
	add_child(_alarm)

func _process(delta: float) -> void:
	_clock += delta
	var bed_target: float = -1.5
	var environment_db := 0.0
	var score_db := -3.0
	if _ritual_age>=0.0:
		environment_db=lerpf(-18.0,-1.0,smoothstep(0.8,3.5,_ritual_age))
		score_db=lerpf(-22.0,-7.0,smoothstep(1.25,6.0,_ritual_age))
		_flood_flow.volume_db=lerpf(-65.0,-10.0,smoothstep(1.0,7.0,_ritual_age))
		_flood_flow.pitch_scale=lerpf(0.85,1.2,ShoreRedSeaState.agitation)
		if _ritual_age>6.0 and not _ritual_siren_started:
			_ritual_siren_started=true
			_siren.play(4.0); _siren_age=0.0; _siren_count+=1
	elif _hill_hush>=0.0:
		_hill_hush+=delta
		environment_db=-12.0*sin(clampf(_hill_hush/2.4,0.0,1.0)*PI)
		if _hill_hush>2.4: _hill_hush=-1.0
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Environment"),environment_db)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Score"),score_db)
	_bed_gain.volume_db=move_toward(_bed_gain.volume_db,bed_target,delta*12.0)
	if _clock >= _next_siren and _ritual_age<0.0 and _clock>=_warning_until:
		_siren.play(4.0)
		_siren_age = 0.0
		_siren_count += 1
		_next_siren = _clock+145.0+35.0*sin(_clock*0.037)
		_warning_until=_clock+38.0
	if _siren_age >= 0.0:
		_siren_age += delta
		var envelope := smoothstep(0.0, 3.5, _siren_age) * (1.0 - smoothstep(12.0, 18.0, _siren_age))
		_siren.volume_db = linear_to_db(maxf(0.0001, envelope)) - (17.0 if _ritual_age>=0 else 15.0) - _score.presence*3.0 - _shelter*(5.0 if _ritual_age>=0.0 else 18.0) - _siren_obstruction*8.0
		_siren.pitch_scale = 1.08 + sin(_clock*0.7)*0.024 + sin(_clock*4.7)*0.006
		if _siren_age >= 18.0:
			_siren.stop()
			_siren_age = -1.0
	if _clock >= _next_metal:
		var listener := get_parent().get_node("Player") as Node3D
		var nearest := 20.0
		var anchor := _metal.global_position
		for site in _rail_sites:
			var distance := site.distance_to(listener.global_position)
			if distance<nearest: nearest=distance;anchor=site
		if nearest<20.0 and not _metal.playing and float(_weather_state.get("wind_strength",0.0))>0.5:
			_metal.global_position=anchor
			_metal.play()
		_next_metal = _clock + 13.0 + sin(_clock) * 4.0
	# Fixed shoreline sources swell with the shared physical wave state.
	var player := get_parent().get_node_or_null("Player") as Node3D
	if player != null:
		_update_coastal_sound(delta,player)
		var lighthouse := get_parent().get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
		var bearing := (lighthouse._curve_point(ShoreLighthouse.CROWN_T)-player.global_position).normalized()
		# Fixed offshore proxy for a scaled-space landmark, rather than a source
		# attached to the listener. Ritual articulation retains its existing bearing.
		_siren.global_position=player.global_position+bearing*260.0 if _ritual_age>=0 else Vector3(-580,45,400)

		var alarm_distance := player.position.distance_to(_alarm.position)
		if alarm_distance < 8.0 and _alarm_armed and _ritual_age<0.0 and _clock>=_warning_until:
			_alarm.play()
			_alarm_age = 0.0
			_alarm_armed = false
			_alarm_count += 1
		if _alarm_age >= 0.0:
			_alarm_age += delta
			_alarm.volume_db = -20.0+linear_to_db(maxf(0.001,1.0-smoothstep(5.0,8.0,_alarm_age)))
			if _alarm_age >= 8.0:
				_alarm.stop()
				_alarm_age = -1.0
		if alarm_distance > 22.0 and _alarm_age < 0.0: _alarm_armed = true
		var witness := get_parent().get_node("ShoreWorld/Props/ForestWitness")
		if not _hill_noticed and witness.seen_seconds>0.25:
			_hill_noticed=true; _hill_hush=0.0
		var motion = lighthouse.aftermath_motion
		var eye: Vector3=player.get_node("FirstPersonCamera").global_position
		var origins: Array[Vector3]=lighthouse.head_render_origins()
		_interference.update(delta,motion,eye,origins)
		if motion.active:
			if not _aftermath_hum.playing:
				_aftermath_hum.play(); _aftermath_stress.play()
			_aftermath_gain=lerpf(_aftermath_gain,maxf(motion.effort.x,motion.effort.y),1.0-exp(-delta*18.0))
			_aftermath_hum.global_position=eye+(origins[0]-eye).normalized()*70.0
			_aftermath_stress.global_position=eye+(origins[1 if motion.growth>0.8 else 0]-eye).normalized()*70.0
			_aftermath_hum.volume_db=linear_to_db(0.035+_aftermath_gain*0.9)-12.0
			_aftermath_hum.pitch_scale=0.82+_aftermath_gain*0.22+motion.head_kick*0.035
			_aftermath_stress.volume_db=linear_to_db(maxf(0.0001,motion.junction_strain*motion.static_amount))*0.85-18.0
			_aftermath_stress.pitch_scale=0.8+_aftermath_gain*0.32
			_vocals.update(delta,motion,eye,origins,_hydra_voices)
		else:
			_aftermath_hum.stop(); _aftermath_stress.stop(); _aftermath_gain=0.0
			for source in _hydra_voices: source.stop(); source.volume_db=-80.0
		_shelter = smoothstep(0.0,35.0,-player.position.y)
		_underwater.volume_db=lerpf(-70.0,-13.0,smoothstep(0.02,0.55,player.underwater_depth))
		_water_filter.cutoff_hz=lerpf(14000.0,1800.0 if _ritual_age>=0.0 else 850.0,smoothstep(0.0,1.2,player.underwater_depth))
		_mix_weather(delta)

func _physics_process(delta: float) -> void:
	var player := get_parent().get_node_or_null("Player") as Node3D
	if player!=null:
		_weather_contacts.physics_update(delta,_weather_state,player)
		_foliage_wind.physics_update(delta,_weather_state,player)

func observe_rain_contacts(contacts: Dictionary,clock: float) -> void:
	_weather_contacts.observe(contacts,clock)

func update_atmosphere(state: Dictionary) -> void:
	_weather_state=state
	_rain_intensity=float(state.rain_intensity)

func _mix_weather(delta: float) -> void:
	if _weather_state.is_empty(): return
	var exposure: float=_weather_state.rain_exposure
	var wind: float=_weather_state.wind_strength
	var shelter := 1.0-exposure
	var canopy: float=1.0 if _weather_state.region=="forest" else 0.0
	var rain_db: float=12.0+lerpf(-30.0,-11.0,pow(_rain_intensity,0.65))-shelter*19.0-_score.presence*3.0
	var wind_db: float=6.0+lerpf(-34.0,-18.0,wind)+linear_to_db(maxf(0.04,float(_weather_state.wind_exposure)))-_score.presence*2.0
	var response := 1.0-exp(-delta*4.0)
	_rain.volume_db=lerpf(_rain.volume_db,rain_db,response)
	_wind.volume_db=lerpf(_wind.volume_db,wind_db-canopy*5.0,response)
	_foliage_wind.update(delta,_weather_state,get_parent().get_node("Player"),_score.presence)
	_weather_contacts.update(delta,_weather_state,get_parent().get_node("Player"),_score.presence)
	_wind_filter.cutoff_hz=lerpf(_wind_filter.cutoff_hz,lerpf(9000.0,1600.0,shelter)*lerpf(1.0,0.60,canopy),response)
	_rain_filter.cutoff_hz=lerpf(_rain_filter.cutoff_hz,lerpf(12000.0,2100.0,shelter),response)

func update_weather(wind_strength: float, rain_intensity: float) -> void:
	_rain_intensity = clampf(rain_intensity, 0.0, 1.0)
	if _rain != null:
		_rain.volume_db = lerpf(-16.0, -10.0, _rain_intensity)-_shelter*15.0-_score.presence*3.0
	if _wind != null:
		_wind.volume_db = lerpf(-25.0, -18.0, wind_strength)-_shelter*5.0-_score.presence*2.0

func update_time_factor(darkness: float) -> void:
	_darkness = darkness

func update_chasm_influence(influence: float) -> void:
	_influence = clampf(influence, 0.0, 1.0)

func play_abyss_fall_cue() -> void:
	# The sudden loss of nearby surf leaves rain and remote warning in the void.
	if _surf != null:
		_surf.volume_db = -35.0

func get_audio_telemetry() -> Dictionary:
	return {"rain_db": _rain.volume_db, "rain_playing": _rain.playing,
		"siren_count": _siren_count, "siren_playing": _siren.playing,
		"siren_age": _siren_age, "clock": _clock,"alarm_count":_alarm_count,"alarm_playing":_alarm.playing}

func _stream(path: String, looping: bool) -> AudioStream:
	var stream := (ShoreResourceCatalog.get_resource(path) as AudioStream).duplicate() as AudioStream
	if stream is AudioStreamOggVorbis:
		stream.loop = looping
	elif stream is AudioStreamMP3:
		stream.loop = looping
	elif stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD if looping else AudioStreamWAV.LOOP_DISABLED
		stream.loop_end=stream.data.size()/(4 if stream.stereo else 2)
	return stream

func _global(label: String, path: String, db: float, bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.name = label
	player.stream = _stream(path, true)
	player.volume_db = db
	player.bus = bus_name
	add_child(player)
	player.play()
	return player

func _spatial(label: String, path: String, at: Vector3, db: float, radius: float, bus_name: String, looping: bool) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	player.name = label
	player.stream = _stream(path, looping)
	player.position = at
	player.volume_db = db
	player.unit_size = radius
	player.max_distance = radius * 8.0
	player.bus = bus_name
	add_child(player)
	if looping:
		player.play()
	return player

func _build_buses() -> void:
	for label in ["Environment", "Rain", "RainContacts", "Wind", "Shore", "Hollow", "Maritime", "ChasmFoley", "Ritual", "WaterBody"]:
		if AudioServer.get_bus_index(label) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, label)
	for label in ["Rain","RainContacts","Wind","Shore","Hollow","Maritime","ChasmFoley"]:
		AudioServer.set_bus_send(AudioServer.get_bus_index(label),"Environment")
	for label in ["Rain","Wind"]:
		var bus := AudioServer.get_bus_index(label)
		var filter: AudioEffectLowPassFilter
		if AudioServer.get_bus_effect_count(bus)==0:
			filter=AudioEffectLowPassFilter.new()
			filter.cutoff_hz=12000.0
			AudioServer.add_bus_effect(bus,filter)
		else: filter=AudioServer.get_bus_effect(bus,0) as AudioEffectLowPassFilter
		if label=="Rain": _rain_filter=filter
		else: _wind_filter=filter
	var bed := AudioServer.get_bus_index("Environment")
	if AudioServer.get_bus_effect_count(bed)==0:
		_bed_gain=AudioEffectAmplify.new()
		_bed_gain.volume_db=-3.0
		AudioServer.add_bus_effect(bed,_bed_gain)
	else: _bed_gain=AudioServer.get_bus_effect(bed,0) as AudioEffectAmplify
	if AudioServer.get_bus_effect_count(bed)<2:
		_water_filter=AudioEffectLowPassFilter.new()
		_water_filter.cutoff_hz=14000.0
		AudioServer.add_bus_effect(bed,_water_filter)
	else: _water_filter=AudioServer.get_bus_effect(bed,1) as AudioEffectLowPassFilter
	var cavern := AudioServer.get_bus_index("ChasmFoley")
	if AudioServer.get_bus_effect_count(cavern)==0:
		var room := AudioEffectReverb.new()
		room.room_size=0.88
		room.wet=0.25
		room.dry=0.85
		AudioServer.add_bus_effect(cavern,room)
	var distant := AudioServer.get_bus_index("Maritime")
	if AudioServer.get_bus_effect_count(distant) == 0:
		var distortion := AudioEffectDistortion.new()
		distortion.mode = AudioEffectDistortion.MODE_ATAN
		distortion.drive = 0.25
		distortion.pre_gain = 3.0
		distortion.post_gain = -7.0
		AudioServer.add_bus_effect(distant,distortion)
		var filter := AudioEffectLowPassFilter.new()
		filter.cutoff_hz = 1850.0
		AudioServer.add_bus_effect(distant, filter)
		var reverb := AudioEffectReverb.new()
		reverb.room_size = 0.88
		reverb.wet = 0.24
		reverb.dry = 0.78
		AudioServer.add_bus_effect(distant, reverb)
	_siren_filter=AudioServer.get_bus_effect(distant,1) as AudioEffectLowPassFilter
	_siren_room=AudioServer.get_bus_effect(distant,2) as AudioEffectReverb
	var master := AudioServer.get_bus_index("Master")
	var protected := false
	for index in AudioServer.get_bus_effect_count(master):
		if AudioServer.get_bus_effect(master,index) is AudioEffectHardLimiter:
			protected = true
	if not protected:
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.2
		limiter.pre_gain_db = -2.5
		limiter.release = 0.32
		AudioServer.add_bus_effect(master, limiter)

func request_warning(_kind: String) -> bool:
	if _ritual_age>=0.0 or _clock<_warning_until: return false
	_warning_until=_clock+38.0
	_siren.stop(); _siren_age=-1.0
	_alarm.stop(); _alarm_age=-1.0
	return true

func set_ritual_mix(age: float) -> void:
	var beginning := age>=0.0 and _ritual_age<0.0
	_ritual_age=age
	if age<0.0:
		_flood_flow.volume_db=-80.0
		_ritual_siren_started=false
		_siren.stop(); _siren_age=-1.0
	if beginning:
		_siren.stop(); _siren_age=-1.0
		_alarm.stop(); _alarm_age=-1.0

## Focused source occlusion and local enclosure, not a global propagation engine.
func _update_coastal_sound(delta: float,player: Node3D) -> void:
	var contacts: Array=get_parent().get_node("ShoreWorld/Ocean/CoastalContacts").contacts
	for i in _surf_voices.size():
		var target: float=-23.0+float(contacts[i].strength)*9.0-_influence*8.0-_score.presence*2.0
		_surf_voices[i].volume_db=lerpf(_surf_voices[i].volume_db,target,1.0-exp(-delta*4.0))
	_siren_obstruction=lerpf(_siren_obstruction,_siren_obstruction_target,1.0-exp(-delta*3.0))
	_siren_filter.cutoff_hz=lerpf(1500.0,650.0,_siren_obstruction)
	_siren_room.wet=lerpf(_siren_room.wet,0.06+_coast_enclosure*0.18,1.0-exp(-delta*2.0))
	_siren_room.dry=0.92
	_acoustic_clock+=delta
	if _acoustic_clock<0.25: return
	_acoustic_clock=0.0
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye.global_position,_siren.global_position)
	query.exclude=[player.get_rid()]
	_siren_obstruction_target=0.0 if space.intersect_ray(query).is_empty() else 1.0
	var blocked := 0
	for direction in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.UP]:
		query.to=eye.global_position+direction*24.0
		if not space.intersect_ray(query).is_empty(): blocked+=1
	_coast_enclosure=float(blocked)/4.0
