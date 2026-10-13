class_name MysteriumAmbience
extends Node3D

## Field recordings establish place; authored SuperCollider cues follow context.
const RAIN_PATH := "res://assets/audio/weather/rain_field.ogg"
const SIREN_PATH := "res://assets/audio/maritime/civil_defense_siren.ogg"
const HYDRA_VOICE_PATHS := [
	"res://assets/audio/aftermath/murmur_0.wav", "res://assets/audio/aftermath/murmur_1.wav",
	"res://assets/audio/aftermath/murmur_2.wav", "res://assets/audio/aftermath/murmur_3.wav",
	"res://assets/audio/aftermath/murmur_4.wav", "res://assets/audio/aftermath/murmur_5.wav",
	"res://assets/audio/aftermath/murmur_6.wav", "res://assets/audio/aftermath/murmur_7.wav",
]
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
var _interference := preload("res://src/audio/hydra_interference.gd").new()
var _flood_flow: AudioStreamPlayer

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
		_hydra_voices.append(source)
	_rain = _global("ForegroundRain", RAIN_PATH, -10.0, "Rain")
	_underwater = _global("SubmergedBubbles","res://assets/audio/maritime/ritual/underwater.wav",-70.0,"WaterBody")
	_flood_flow = _global("FloodPressure","res://assets/audio/abyss/water_belches.wav",-80.0,"WaterBody")
	_wind = _global("CoastalWind", "res://assets/audio/ambience/wind.ogg", -24.0, "Wind")
	_surf = _spatial("ShoreWash", "res://assets/audio/ambience/shore.mp3", Vector3(-30,-3,25), -13.0, 70.0, "Shore", true)
	# Preserve spatial falloff without amplifying a swimmer's nearby wash above
	# the weather bed's headroom (unit_size otherwise boosts close listeners).
	_surf.max_db=-6.0
	_siren = _spatial("DistantCivilDefence", SIREN_PATH, Vector3(-250,40,650), -60.0, 600.0, "Maritime", false)
	_metal = _spatial("LooseGuardrail", "res://assets/audio/vehicles/engine_tick.wav", Vector3(-6,1,28), -26.0, 24.0, "Hollow", false)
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
		_next_siren = INF
		_warning_until=_clock+38.0
	if _siren_age >= 0.0:
		_siren_age += delta
		var envelope := smoothstep(0.0, 3.5, _siren_age) * (1.0 - smoothstep(12.0, 18.0, _siren_age))
		_siren.volume_db = linear_to_db(maxf(0.0001, envelope)) - 17.0 - _score.presence*3.0 - _shelter*(5.0 if _ritual_age>=0.0 else 18.0)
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
		var lighthouse := get_parent().get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
		var bearing := (lighthouse._curve_point(ShoreLighthouse.CROWN_T)-player.global_position).normalized()
		_siren.global_position=player.global_position+bearing*260.0
		_surf.volume_db = -17.0 - _influence * 5.0 - _score.presence*2.0
		_metal.position.z = minf(player.position.z + 6.0, 137.0)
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
			_aftermath_gain=lerpf(_aftermath_gain,motion.strain,1.0-exp(-delta*18.0))
			_aftermath_hum.global_position=eye+(origins[0]-eye).normalized()*70.0
			_aftermath_stress.global_position=eye+(origins[1 if motion.growth>0.8 else 0]-eye).normalized()*70.0
			_aftermath_hum.volume_db=linear_to_db(0.035+_aftermath_gain*0.9)-12.0
			_aftermath_hum.pitch_scale=0.82+_aftermath_gain*0.22+motion.head_kick*0.035
			_aftermath_stress.volume_db=linear_to_db(maxf(0.0001,motion.junction_strain*motion.static_amount))*0.85-18.0
			_aftermath_stress.pitch_scale=0.8+_aftermath_gain*0.32
			for voice in 8:
				var head_index := voice/4
				var source := _hydra_voices[voice]
				var emergence := 1.0 if head_index==0 else smoothstep(0.79,0.98,motion.growth)
				if emergence<=0.0:
					source.stop()
					continue
				if not source.playing: source.play(fmod(float(voice)*2.31,19.0))
				# Rendering and audio share the compressed optical origins. Mapping
				# radius is bounded, but its bearing is exact for each moving head.
				source.global_position=eye+(origins[head_index]-eye).normalized()*70.0
				var local_strain: float=absf(motion.joints[4+voice%4]) if head_index==0 else absf(motion.secondary_joints[1+voice%4])
				var optical_gain: float=0.82+0.18*clampf(motion.head_light[head_index],0.0,1.0)
				var breath_gain: float=0.5+0.5*motion.breath[head_index]
				var gain: float=(0.32+motion.head_strain[head_index]*0.45+local_strain*0.15+breath_gain*0.35+motion.opposition*0.28)*optical_gain*emergence
				var role_db: float=[-1.5,-3.0,-6.0,-10.0][voice%4]
				# Blackout buries upper voices; red load swells the throat, never words.
				if motion.minds.optics[head_index]==2 and voice%4>=2: gain*=0.012
				if motion.minds.optics[head_index]==1: gain*=1.12 if voice%4<2 else 0.8
				if motion.minds.optics[head_index]==0: gain*=0.48 if voice%4>=2 else 0.85
				gain*=0.9 if head_index==0 else 0.82+0.15*breath_gain
				source.volume_db=lerpf(source.volume_db,linear_to_db(maxf(0.0001,gain))+role_db,1.0-exp(-delta*9.0))
				source.pitch_scale=0.88+float(voice%4)*0.025+motion.head_response[head_index]*0.07
		else:
			_aftermath_hum.stop(); _aftermath_stress.stop(); _aftermath_gain=0.0
			for source in _hydra_voices: source.stop(); source.volume_db=-80.0
		_shelter = smoothstep(0.0,35.0,-player.position.y)
		_underwater.volume_db=lerpf(-70.0,-13.0,smoothstep(0.02,0.55,player.underwater_depth))
		_water_filter.cutoff_hz=lerpf(14000.0,1800.0 if _ritual_age>=0.0 else 850.0,smoothstep(0.0,1.2,player.underwater_depth))
		_rain.volume_db = lerpf(-16.0,-10.0,_rain_intensity)-_shelter*15.0-_score.presence*3.0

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
	for label in ["Environment", "Rain", "Wind", "Shore", "Hollow", "Maritime", "ChasmFoley", "Ritual", "WaterBody"]:
		if AudioServer.get_bus_index(label) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, label)
	for label in ["Rain","Wind","Shore","Hollow","Maritime","ChasmFoley"]:
		AudioServer.set_bus_send(AudioServer.get_bus_index(label),"Environment")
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
