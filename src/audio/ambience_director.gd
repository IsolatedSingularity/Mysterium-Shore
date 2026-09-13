class_name MysteriumAmbience
extends Node3D

## Field recordings establish place; authored SuperCollider cues follow context.
const RAIN_PATH := "res://assets/audio/weather/rain_field.ogg"
const SIREN_PATH := "res://assets/audio/maritime/civil_defense_siren.ogg"
var _rain: AudioStreamPlayer
var _wind: AudioStreamPlayer
var _surf: AudioStreamPlayer3D
var _siren: AudioStreamPlayer3D
var _metal: AudioStreamPlayer3D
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
var _chasm_score: AudioStreamPlayer
var _watch_bass: AudioStreamPlayer

func _ready() -> void:
	_build_buses()
	_rain = _global("ForegroundRain", RAIN_PATH, -10.0, "Rain")
	_wind = _global("CoastalWind", "res://assets/audio/ambience/wind.ogg", -24.0, "Wind")
	_surf = _spatial("ShoreWash", "res://assets/audio/ambience/shore.mp3", Vector3(-30,-3,25), -13.0, 70.0, "Shore", true)
	_siren = _spatial("DistantCivilDefence", SIREN_PATH, Vector3(-250,40,650), -60.0, 600.0, "Maritime", false)
	_metal = _spatial("LooseGuardrail", "res://assets/audio/vehicles/engine_tick.wav", Vector3(-6,1,28), -26.0, 24.0, "Hollow", false)
	_chasm_score=_global("BowedChasmSteel","res://assets/audio/abyss/metallic_chasm.wav",-80,"Hollow")
	_watch_bass=_global("LighthousePressure","res://assets/audio/abyss/lighthouse_pressure.wav",-80,"Hollow")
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
	if _clock >= _next_siren:
		_siren.play(4.0)
		_siren_age = 0.0
		_siren_count += 1
		_next_siren = _clock + 44.0 + sin(_siren_count * 2.4) * 9.0
	if _siren_age >= 0.0:
		_siren_age += delta
		var envelope := smoothstep(0.0, 3.5, _siren_age) * (1.0 - smoothstep(12.0, 18.0, _siren_age))
		_siren.volume_db = linear_to_db(maxf(0.0001, envelope)) - 12.5
		_siren.pitch_scale = 1.08 + sin(_clock*0.7)*0.024 + sin(_clock*4.7)*0.006
		if _siren_age >= 18.0:
			_siren.stop()
			_siren_age = -1.0
	if _clock >= _next_metal:
		_metal.play()
		_next_metal = _clock + 13.0 + sin(_clock) * 4.0
	# The surf follows the listener along the coast while staying seaward.
	var player := get_parent().get_node_or_null("Player") as Node3D
	if player != null:
		_surf.position.z = minf(player.position.z, 125.0)
		_surf.volume_db = -13.0 - _influence * 5.0
		_metal.position.z = minf(player.position.z + 6.0, 137.0)
		var alarm_distance := player.position.distance_to(_alarm.position)
		if alarm_distance < 8.0 and _alarm_armed:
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
		_shelter = smoothstep(0.0,35.0,-player.position.y)
		_rain.volume_db = lerpf(-16.0,-8.0,_rain_intensity)-_shelter*9.0
		_chasm_score.volume_db=-7.0+linear_to_db(maxf(0.0001,_shelter))
		var attention := smoothstep(0.62,1.0,_influence)*(1.0-_shelter)
		_watch_bass.volume_db=-14.0+linear_to_db(maxf(0.0001,attention))

func update_weather(wind_strength: float, rain_intensity: float) -> void:
	_rain_intensity = clampf(rain_intensity, 0.0, 1.0)
	if _rain != null:
		_rain.volume_db = lerpf(-16.0, -8.0, _rain_intensity)-_shelter*9.0
	if _wind != null:
		_wind.volume_db = lerpf(-29.0, -21.0, wind_strength)+_shelter*5.0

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
	for label in ["Rain", "Wind", "Shore", "Hollow", "Maritime", "ChasmFoley"]:
		if AudioServer.get_bus_index(label) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, label)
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
		distortion.drive = 0.78
		distortion.pre_gain = 9.0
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
