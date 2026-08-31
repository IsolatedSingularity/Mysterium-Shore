class_name MysteriumAmbience
extends Node3D

## Audio director for Mysterium Shore.
## Manages layered environmental soundscapes: shoreline surf, cliff resonance,
## overhead power-line whistling, roadside hazard relay clicks, and distant foghorns.

var _metal_player: AudioStreamPlayer3D
var _metal_timer: float = 14.0

var _foghorn_player: AudioStreamPlayer3D
var _foghorn_timer: float = 18.0

var _hazard_player: AudioStreamPlayer3D
var _engine_tick_player: AudioStreamPlayer3D
var _engine_tick_timer: float = 3.5

var _creepy_drone_player: AudioStreamPlayer
var _drone_shadow_player: AudioStreamPlayer
var _wind_player: AudioStreamPlayer
var _rain_player: AudioStreamPlayer
var _chasm_resonance_player: AudioStreamPlayer3D
var _abyss_wind_player: AudioStreamPlayer3D
var _earth_groan_player: AudioStreamPlayer3D
var _earth_groan_timer: float = 25.0
var _current_darkness: float = 0.0
var _current_wind: float = 0.45
var _chasm_influence: float = 0.0
var _mix_clock: float = 0.0
var _current_breath: float = 0.0
var _drone_pressure: float = 0.0

func _ready() -> void:
	_configure_audio_buses()
	_setup_ambient_loops()
	_setup_sfx_emitters()

func _process(delta: float) -> void:
	_mix_clock += delta
	_drone_pressure = accumulate_pressure(_drone_pressure, _chasm_influence, delta)
	_apply_chasm_mix()
	_process_metal_creaks(delta)
	_process_foghorn(delta)
	_process_engine_ticks(delta)
	_process_earth_groans(delta)

func update_time_factor(darkness: float) -> void:
	_current_darkness = darkness
	_apply_chasm_mix()


func update_chasm_influence(influence: float) -> void:
	_chasm_influence = clampf(influence, 0.0, 1.0)
	_apply_chasm_mix()


func get_drone_telemetry() -> Dictionary:
	return {"pressure": _drone_pressure, "breath": _current_breath, "volume_db": _creepy_drone_player.volume_db if _creepy_drone_player != null else -60.0}


func _apply_chasm_mix() -> void:
	var escalation := pow(_chasm_influence, 0.72)
	_current_breath = breath_envelope(_mix_clock, _chasm_influence)
	if _creepy_drone_player and is_instance_valid(_creepy_drone_player):
		_creepy_drone_player.volume_db = drone_mix_db(_chasm_influence, _current_darkness, _mix_clock, _drone_pressure)
		_creepy_drone_player.pitch_scale = lerpf(0.76, 0.98, _current_breath * escalation) + sin(_mix_clock * 0.17) * 0.009 * escalation
	if _drone_shadow_player and is_instance_valid(_drone_shadow_player):
		_drone_shadow_player.volume_db = lerpf(-54.0, -19.0, escalation) + _drone_pressure * escalation * 13.0 + _current_breath * escalation * 6.0 + _current_darkness * 0.8
		_drone_shadow_player.pitch_scale = 0.46 + _current_breath * escalation * 0.040 + sin(_mix_clock * 0.071 + 2.2) * 0.008 * escalation
	if _chasm_resonance_player and is_instance_valid(_chasm_resonance_player):
		_chasm_resonance_player.volume_db = lerpf(-38.0, -18.0, pow(_chasm_influence, 0.86)) + _drone_pressure * escalation * 9.0 + _current_breath * escalation * 4.0 + _current_darkness * 1.0
		_chasm_resonance_player.pitch_scale = lerpf(0.78, 0.96, _current_breath * escalation)
	if _abyss_wind_player and is_instance_valid(_abyss_wind_player):
		_abyss_wind_player.volume_db = lerpf(-32.0, -17.0, pow(_chasm_influence, 0.92)) + _current_breath * escalation * 2.0
	if _earth_groan_player and is_instance_valid(_earth_groan_player):
		_earth_groan_player.volume_db = lerpf(-31.0, -16.0, pow(_chasm_influence, 0.88))


static func breath_period(influence: float) -> float:
	return lerpf(19.0, 10.5, pow(clampf(influence, 0.0, 1.0), 0.72))


static func breath_envelope(clock: float, influence: float) -> float:
	var period := breath_period(influence)
	var phase := fposmod(clock, period) / period
	var raw := 0.0
	if phase < 0.68:
		raw = smoothstep(0.0, 1.0, phase / 0.68)
	else:
		raw = 1.0 - smoothstep(0.0, 1.0, (phase - 0.68) / 0.32)
	var breath_index: float = floorf(clock / period)
	var cycle_weight := 0.88 + sin(breath_index * 2.399 + 0.7) * 0.12
	return clampf(pow(raw, 1.35) * cycle_weight, 0.0, 1.0)


static func accumulate_pressure(current: float, influence: float, delta: float) -> float:
	var clamped_influence := clampf(influence, 0.0, 1.0)
	var proximity_floor := pow(clamped_influence, 0.68) * 0.42
	var accumulated := current + maxf(delta, 0.0) * clamped_influence * lerpf(0.012, 0.045, clamped_influence)
	return clampf(maxf(accumulated, proximity_floor), 0.0, 1.0)


static func drone_mix_db(influence: float, darkness: float, clock: float, pressure: float = 0.0) -> float:
	var clamped_influence := clampf(influence, 0.0, 1.0)
	var escalation := pow(clamped_influence, 0.72)
	var cumulative_floor := lerpf(-46.0, -20.0, escalation) + clampf(pressure, 0.0, 1.0) * escalation * 12.0
	var breathing_surge := breath_envelope(clock, clamped_influence) * escalation * 8.0
	return minf(cumulative_floor + breathing_surge + clampf(darkness, 0.0, 1.0) * escalation * 1.4, -2.4)

func update_weather(wind_strength: float, rain_intensity: float) -> void:
	_current_wind = clampf(wind_strength, 0.0, 1.0)
	if _wind_player and is_instance_valid(_wind_player):
		var wind_db := lerpf(-23.0, -14.0, _current_wind) - _chasm_influence * (2.4 + _current_breath * 3.5)
		_wind_player.volume_db = lerpf(_wind_player.volume_db, wind_db, 0.08)
		_wind_player.pitch_scale = lerpf(0.94, 1.06, _current_wind)
	if _rain_player and is_instance_valid(_rain_player):
		var rain_db := lerpf(-34.0, -21.5, clampf(rain_intensity, 0.0, 1.0)) - _chasm_influence * 1.8
		_rain_player.volume_db = lerpf(_rain_player.volume_db, rain_db, 0.10)
		_rain_player.pitch_scale = lerpf(0.97, 1.025, _current_wind)

func _configure_audio_buses() -> void:
	_ensure_bus("Wind")
	_ensure_bus("Shore")
	_ensure_bus("Hollow")
	_ensure_bus("Maritime")

	# A final ceiling protects against the sum of spatial emitters and preserves
	# the intended dynamics upstream instead of globally turning the scene down.
	var master_index := AudioServer.get_bus_index("Master")
	if not _has_limiter(master_index):
		var limiter := AudioEffectHardLimiter.new()
		limiter.ceiling_db = -1.2
		limiter.pre_gain_db = -2.5
		limiter.release = 0.32
		AudioServer.add_bus_effect(master_index, limiter)
	
	var shore_index := AudioServer.get_bus_index("Shore")
	if AudioServer.get_bus_effect_count(shore_index) == 0:
		var reverb := AudioEffectReverb.new()
		reverb.room_size = 0.45
		reverb.damping = 0.65
		reverb.wet = 0.20
		reverb.dry = 0.88
		AudioServer.add_bus_effect(shore_index, reverb)
		
	var hollow_index := AudioServer.get_bus_index("Hollow")
	if AudioServer.get_bus_effect_count(hollow_index) == 0:
		var delay := AudioEffectDelay.new()
		delay.dry = 0.82
		delay.tap1_active = true
		delay.tap1_delay_ms = 240.0
		delay.tap1_level_db = -14.0
		delay.feedback_active = true
		delay.feedback_delay_ms = 480.0
		delay.feedback_level_db = -18.0
		AudioServer.add_bus_effect(hollow_index, delay)
		
		var dark_reverb := AudioEffectReverb.new()
		dark_reverb.room_size = 0.84
		dark_reverb.damping = 0.78
		dark_reverb.wet = 0.26
		dark_reverb.dry = 0.82
		AudioServer.add_bus_effect(hollow_index, dark_reverb)
		
	var maritime_index := AudioServer.get_bus_index("Maritime")
	if AudioServer.get_bus_effect_count(maritime_index) == 0:
		var sea_reverb := AudioEffectReverb.new()
		sea_reverb.room_size = 0.92
		sea_reverb.damping = 0.50
		sea_reverb.wet = 0.38
		sea_reverb.dry = 0.75
		AudioServer.add_bus_effect(maritime_index, sea_reverb)

	_add_bus_compressor("Wind", -18.0, 1.55, 8000.0, 360.0)
	_add_bus_compressor("Shore", -17.0, 1.65, 9000.0, 380.0)
	_add_bus_compressor("Hollow", -7.0, 1.6, 18000.0, 520.0)
	_add_bus_compressor("Maritime", -12.0, 1.55, 12000.0, 430.0)

func _has_compressor(bus_index: int) -> bool:
	for effect_index in AudioServer.get_bus_effect_count(bus_index):
		if AudioServer.get_bus_effect(bus_index, effect_index) is AudioEffectCompressor:
			return true
	return false

func _has_limiter(bus_index: int) -> bool:
	for effect_index in AudioServer.get_bus_effect_count(bus_index):
		if AudioServer.get_bus_effect(bus_index, effect_index) is AudioEffectHardLimiter or AudioServer.get_bus_effect(bus_index, effect_index) is AudioEffectLimiter:
			return true
	return false

func _add_bus_compressor(bus_name: String, threshold_db: float, ratio: float, attack_us: float, release_ms: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0 or _has_compressor(bus_index):
		return
	var compressor := AudioEffectCompressor.new()
	compressor.threshold = threshold_db
	compressor.ratio = ratio
	compressor.attack_us = attack_us
	compressor.release_ms = release_ms
	AudioServer.add_bus_effect(bus_index, compressor)

func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)

func _setup_ambient_loops() -> void:
	# Global coastal wind backdrop
	_wind_player = _add_global_stream("res://assets/audio/ambience/wind.ogg", -20.0, "Wind")
	_wind_player.name = "CoastalWind"
	
	# Procedural rain bed keeps the weather audible without requiring another asset.
	_rain_player = _add_global_stream_from_stream(_generate_rain_loop(), -31.0, "Shore")
	_rain_player.name = "RainAmbience"
	
	# Shoreline surf emitters along the coastline
	_add_spatial_stream("res://assets/audio/ambience/shore.mp3", Vector3(-24.0, -2.8, -30.0), -14.0, 130.0, "Shore")
	_add_spatial_stream("res://assets/audio/ambience/shore.mp3", Vector3(-24.0, -2.8, 30.0), -14.0, 130.0, "Shore")
	
	# Cavernous hollow resonance in cliff cavities
	_add_spatial_stream("res://assets/audio/ambience/cliff_resonance.ogg", Vector3(12.0, 2.5, 50.0), -28.0, 55.0, "Hollow")
	_add_spatial_stream("res://assets/audio/ambience/cliff_resonance.ogg", Vector3(12.0, 2.5, -45.0), -29.0, 55.0, "Hollow")
	
	# Eerie utility wire wind whistling
	_add_spatial_stream("res://assets/audio/weather/wire_wind.wav", Vector3(6.0, 6.5, 0.0), -29.0, 65.0, "Wind")

	# Creepy background drone
	_creepy_drone_player = _add_global_stream("res://assets/audio/abyss/creepy_drone.wav", -44.0, "Hollow")
	_creepy_drone_player.name = "EscalatingAbyssOST"
	# A half-speed phase-offset copy supplies the subharmonic body of each breath
	# without forcing the primary layer into clipping.
	_drone_shadow_player = _add_global_stream("res://assets/audio/abyss/creepy_drone.wav", -62.0, "Hollow")
	_drone_shadow_player.name = "AbyssOSTShadow"
	_drone_shadow_player.pitch_scale = 0.503
	_drone_shadow_player.seek(8.0)

func _setup_sfx_emitters() -> void:
	# Procedural guardrail metal strain
	_metal_player = AudioStreamPlayer3D.new()
	_metal_player.name = "GuardrailCreak"
	_metal_player.stream = _generate_metal_creak()
	_metal_player.bus = "Hollow"
	_metal_player.volume_db = -18.0
	_metal_player.max_distance = 64.0
	_metal_player.position = Vector3(-5.2, 1.2, 18.0)
	add_child(_metal_player)
	
	# Distant marine foghorn from the lighthouse
	_foghorn_player = AudioStreamPlayer3D.new()
	_foghorn_player.name = "Foghorn"
	_foghorn_player.stream = _load_audio("res://assets/audio/maritime/foghorn_echo.wav")
	_foghorn_player.bus = "Maritime"
	_foghorn_player.volume_db = -18.0
	_foghorn_player.unit_size = 4400.0
	_foghorn_player.max_distance = 1000000.0
	_foghorn_player.position = Vector3(-520000.0, 420000.0, 45000.0)
	add_child(_foghorn_player)
	
	# Parked car hazard flasher relay click
	_hazard_player = AudioStreamPlayer3D.new()
	_hazard_player.name = "HazardRelay"
	var hazard_stream: AudioStream = _load_audio("res://assets/audio/vehicles/hazard_relay.wav")
	_set_loop(hazard_stream)
	_hazard_player.stream = hazard_stream
	_hazard_player.bus = "Wind"
	_hazard_player.volume_db = -21.0
	_hazard_player.unit_size = 5.0
	_hazard_player.max_distance = 28.0
	_hazard_player.position = Vector3(-3.2, 0.8, -14.0)
	add_child(_hazard_player)
	_hazard_player.play()
	
	# Vehicle engine cooldown tick
	_engine_tick_player = AudioStreamPlayer3D.new()
	_engine_tick_player.name = "EngineCooldownTick"
	_engine_tick_player.stream = _load_audio("res://assets/audio/vehicles/engine_tick.wav")
	_engine_tick_player.bus = "Wind"
	_engine_tick_player.volume_db = -24.0
	_engine_tick_player.unit_size = 3.0
	_engine_tick_player.max_distance = 18.0
	_engine_tick_player.position = Vector3(-3.2, 0.6, -13.2)
	add_child(_engine_tick_player)

	# Abyss wind (deep bass and cavernous resonance at the end of the road)
	_abyss_wind_player = _add_spatial_stream("res://assets/audio/abyss/abyss_wind.wav", Vector3(0.0, -12.0, 184.0), -29.0, 260.0, "Hollow")

	# A quiet, looping subharmonic gives the chasm a physical low-end presence
	# before the louder randomized earth groans arrive.
	_chasm_resonance_player = AudioStreamPlayer3D.new()
	_chasm_resonance_player.name = "ChasmResonance"
	_chasm_resonance_player.stream = _generate_chasm_resonance()
	_set_loop(_chasm_resonance_player.stream)
	_chasm_resonance_player.bus = "Hollow"
	_chasm_resonance_player.volume_db = -31.0
	_chasm_resonance_player.unit_size = 24.0
	_chasm_resonance_player.max_distance = 250.0
	_chasm_resonance_player.position = Vector3(0.0, -30.0, 184.0)
	add_child(_chasm_resonance_player)
	_chasm_resonance_player.play()
	
	# Tectonic earth groan at the abyss
	_earth_groan_player = AudioStreamPlayer3D.new()
	_earth_groan_player.name = "EarthGroan"
	_earth_groan_player.stream = _load_audio("res://assets/audio/abyss/earth_groan.wav")
	_earth_groan_player.bus = "Hollow"
	_earth_groan_player.volume_db = -29.0
	_earth_groan_player.unit_size = 55.0
	_earth_groan_player.max_distance = 320.0
	_earth_groan_player.position = Vector3(0.0, -48.0, 196.0)
	add_child(_earth_groan_player)

func _process_metal_creaks(delta: float) -> void:
	_metal_timer -= delta
	if _metal_timer <= 0.0:
		_metal_player.position.z = randf_range(-52.0, 52.0)
		_metal_player.pitch_scale = randf_range(0.74, 1.05)
		_metal_player.play()
		_metal_timer = randf_range(20.0, 38.0)

func _process_foghorn(delta: float) -> void:
	_foghorn_timer -= delta
	if _foghorn_timer <= 0.0:
		_foghorn_player.pitch_scale = randf_range(0.96, 1.03)
		_foghorn_player.play()
		_foghorn_timer = randf_range(35.0, 60.0)

func _process_engine_ticks(delta: float) -> void:
	_engine_tick_timer -= delta
	if _engine_tick_timer <= 0.0:
		_engine_tick_player.pitch_scale = randf_range(0.85, 1.20)
		_engine_tick_player.play()
		_engine_tick_timer = randf_range(2.0, 6.5)

func _process_earth_groans(delta: float) -> void:
	_earth_groan_timer -= delta
	if _earth_groan_timer <= 0.0:
		_earth_groan_player.pitch_scale = randf_range(0.85, 1.1)
		_earth_groan_player.play()
		var pressure := maxf(_current_darkness * 0.35, _chasm_influence)
		var base_min = lerpf(72.0, 13.0, pressure)
		var base_max = lerpf(105.0, 24.0, pressure)
		_earth_groan_timer = randf_range(base_min, base_max)

func _add_global_stream(path: String, volume_db: float, bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	var stream: AudioStream = _load_audio(path)
	if stream != null:
		_set_loop(stream)
		player.stream = stream
	player.volume_db = volume_db
	player.bus = bus_name
	add_child(player)
	player.play()
	return player

func _add_global_stream_from_stream(stream: AudioStream, volume_db: float, bus_name: String) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	if stream != null:
		_set_loop(stream)
		player.stream = stream
	player.volume_db = volume_db
	player.bus = bus_name
	add_child(player)
	player.play()
	return player

func _add_spatial_stream(path: String, at: Vector3, volume_db: float, max_dist: float, bus_name: String) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	var stream: AudioStream = _load_audio(path)
	if stream != null:
		_set_loop(stream)
		player.stream = stream
	player.position = at
	player.volume_db = volume_db
	player.max_distance = max_dist
	player.unit_size = 7.0
	player.bus = bus_name
	add_child(player)
	player.play()
	return player

var _fall_cue_player: AudioStreamPlayer = null

func play_abyss_fall_cue() -> void:
	if _fall_cue_player == null:
		_fall_cue_player = AudioStreamPlayer.new()
		_fall_cue_player.name = "AbyssFallCue"
		var stream: AudioStream = _load_audio("res://assets/audio/abyss/abyss_wind.wav")
		if stream != null:
			if stream is AudioStreamWAV:
				var wav := (stream as AudioStreamWAV).duplicate() as AudioStreamWAV
				wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
				_fall_cue_player.stream = wav
			else:
				_fall_cue_player.stream = stream
		_fall_cue_player.bus = "Hollow"
		_fall_cue_player.volume_db = -10.0
		add_child(_fall_cue_player)
	_fall_cue_player.pitch_scale = randf_range(0.85, 0.95)
	_fall_cue_player.play()

func _load_audio(path: String) -> AudioStream:
	return ShoreResourceCatalog.get_resource(path) as AudioStream

func _set_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
	elif stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = wav.data.size() / (2 if wav.format == AudioStreamWAV.FORMAT_16_BITS else 1)

func _generate_metal_creak() -> AudioStreamWAV:
	var sample_count := 33075
	var byte_data := PackedByteArray()
	byte_data.resize(sample_count * 2)
	
	for i in sample_count:
		var t := float(i) / 22050.0
		var envelope := sin(clampf(t / 1.5, 0.0, 1.0) * PI)
		var bend := 510.0 - t * 230.0 + sin(t * 5.0) * 42.0
		var tone := sin(t * TAU * bend) * 0.42 + sin(t * TAU * bend * 1.93) * 0.15
		byte_data.encode_s16(i * 2, int(clampf(tone * envelope, -1.0, 1.0) * 32767.0))
		
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = byte_data
	return stream

func _generate_rain_loop() -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := sample_rate * 2
	var byte_data := PackedByteArray()
	byte_data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 441903

	for i in sample_count:
		var t := float(i) / float(sample_rate)
		var slow_rise := 0.78 + 0.22 * sin(t * TAU * 0.43)
		var shimmer := sin(t * TAU * 3180.0) * 0.045 + sin(t * TAU * 4870.0) * 0.025
		var noise := rng.randf_range(-1.0, 1.0) * 0.16
		var sample_val := (noise + shimmer) * slow_rise
		byte_data.encode_s16(i * 2, int(clampf(sample_val, -1.0, 1.0) * 32767.0))

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = byte_data
	return stream

func _generate_chasm_resonance() -> AudioStreamWAV:
	var sample_rate := 22050
	var sample_count := sample_rate * 6
	var byte_data := PackedByteArray()
	byte_data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 19081997

	for i in sample_count:
		var t := float(i) / float(sample_rate)
		var pulse := 0.72 + 0.28 * sin(t * TAU / 6.0)
		var sub := sin(t * TAU * 31.0 + sin(t * 0.72) * 1.8) * 0.42
		var body := sin(t * TAU * 47.0) * 0.18 + sin(t * TAU * 73.0) * 0.08
		var grit := rng.randf_range(-1.0, 1.0) * 0.025
		var sample_val := (sub + body + grit) * pulse
		byte_data.encode_s16(i * 2, int(clampf(sample_val, -1.0, 1.0) * 32767.0))

	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = byte_data
	return stream
