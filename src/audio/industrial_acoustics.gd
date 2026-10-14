extends Node3D
## Finite events at actual equipment. Ambience remains the sole bus gain owner.
var sources: Array[AudioStreamPlayer3D]=[]
var events: Array[Dictionary]=[]
var _game: Node3D
var _elapsed := 0.0
var _until_event := 8.5
var _sequence := 0
var _rng := RandomNumberGenerator.new()

func configure(game: Node3D) -> void:
	name="IndustrialAcoustics"; _game=game; _rng.seed=471913
	var installation=game.get_node("ShoreWorld/Abyss/IndustrialInstallation")
	var locations: Array=installation.sources
	for i in locations.size():
		var source := AudioStreamPlayer3D.new(); source.name="Equipment%d"%i
		source.stream=load("res://assets/audio/industrial/"+["pressure","settle","drain"][i%3]+".wav")
		source.bus="ChasmFoley"; source.volume_db=-11.0; source.max_db=-10.0
		source.unit_size=16; source.max_distance=155; source.panning_strength=0.65
		source.attenuation_filter_cutoff_hz=2400; source.attenuation_filter_db=-18
		source.position=locations[i]; add_child(source); sources.append(source)

func _process(delta: float) -> void:
	_elapsed+=delta
	var player: Node3D=_game.get_node("Player")
	if _game.get_node("ShoreRitual").age>=0 or _game._is_respawning:
		for source in sources: source.stop()
		_until_event=maxf(_until_event,9.0); return
	if player.position.z<135 or player.position.y>1.0: return
	_until_event-=delta
	if _until_event>0: return
	# Choose an audible installed source; never drag an emitter onto the listener.
	var candidates: Array[int]=[]
	for i in sources.size():
		if sources[i].global_position.distance_to(player.global_position)<125: candidates.append(i)
	if candidates.is_empty(): return
	var index: int=candidates[_sequence%candidates.size()]
	sources[index].play(); _sequence+=1
	events.append({"time":_elapsed,"source":index,"position":str(sources[index].position),"stream":sources[index].stream.resource_path})
	_until_event=_rng.randf_range(18,34)
