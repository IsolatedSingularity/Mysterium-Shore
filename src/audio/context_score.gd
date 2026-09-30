extends Node

## Proximity selects a performance; short crossfades preserve resumable playheads.
const TRACKS := {
	"watch": "res://assets/audio/score/counterweight-vault.wav",
	"ocean": "res://assets/audio/score/listening-membrane.wav",
	"stairs": "res://assets/audio/score/dead-letter-circuit.wav",
	"red_sea": "res://assets/audio/score/lacuna-relay.wav",
}
const GAINS := {"watch": -2.0, "ocean": -3.0, "stairs": 12.0, "red_sea": 3.0}
const STABLE_SECONDS := 0.65
const REPEAT_GAP := 18.0
const CROSSFADE := 1.6
var voice: AudioStreamPlayer
var active := ""
var desired := ""
var candidate := ""
var stable_seconds := 0.0
var age := 0.0
var played_seconds := 0.0
var clock := 0.0
var presence := 0.0
var next_allowed: Dictionary = {}
var bookmarks: Dictionary = {}
var events: Array[Dictionary] = []
var _voices: Dictionary = {}
var _weights: Dictionary = {}
var _player: ShorePlayer
var _director: Node

func configure(player: ShorePlayer, director: Node) -> void:
	name = "ContextScore"
	_player = player
	_director = director
	if AudioServer.get_bus_index("Score") < 0:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count-1,"Score")
	for context in TRACKS:
		var channel := AudioStreamPlayer.new()
		channel.name = context.capitalize()
		channel.bus = "Score"
		var stream := (ShoreResourceCatalog.get_resource(TRACKS[context]) as AudioStreamWAV).duplicate() as AudioStreamWAV
		stream.loop_mode = AudioStreamWAV.LOOP_DISABLED
		channel.stream = stream
		channel.volume_db = -80.0
		add_child(channel)
		channel.finished.connect(_finished.bind(context))
		_voices[context] = channel
		_weights[context] = 0.0
	voice = _voices.watch

func _process(delta: float) -> void:
	clock += delta
	var context := context_for(_player.global_position,_player.is_in_water,_player.is_in_red_water,_director._influence)
	if context != candidate:
		candidate = context
		stable_seconds = 0.0
	else:
		stable_seconds += delta
	if stable_seconds >= STABLE_SECONDS: desired = candidate
	if desired != active and not _has_outgoing():
		if desired.is_empty(): active = ""
		elif clock >= float(next_allowed.get(desired,0.0)): _start(desired)
	age += delta
	presence = 0.0
	for id in _voices:
		var channel: AudioStreamPlayer = _voices[id]
		var weight := move_toward(float(_weights[id]),1.0 if id==active else 0.0,delta/CROSSFADE)
		_weights[id] = weight
		if channel.playing:
			var at := channel.get_playback_position()
			var tail := smoothstep(0.0,1.2,channel.stream.get_length()-at)
			channel.volume_db = float(GAINS[id])+linear_to_db(maxf(0.0001,weight*tail))
			presence = maxf(presence,weight*tail)
			if id==active: played_seconds = at
			elif weight<=0.0:
				bookmarks[id] = at
				_record("pause",id,at)
				channel.stop()

static func context_for(at: Vector3,in_water: bool,in_red_water: bool,influence: float) -> String:
	var shaft := Vector2(at.x,at.z-196.0).length()<108.0
	if in_red_water or (at.y < -103.0 and shaft): return "red_sea"
	if in_water: return "ocean"
	if at.y < -6.0 and shaft: return "stairs"
	if influence >= 0.74: return "watch"
	return ""

func _has_outgoing() -> bool:
	for id in _voices:
		if id!=active and (_voices[id] as AudioStreamPlayer).playing: return true
	return false

func _start(context: String) -> void:
	active = context
	age = 0.0
	voice = _voices[context]
	if not voice.playing:
		played_seconds = float(bookmarks.get(context,6.0 if context=="watch" else 0.0))
		voice.play(played_seconds)
		_record("resume" if bookmarks.has(context) else "start",context,played_seconds)

func _finished(context: String) -> void:
	_record("finish",context,(_voices[context] as AudioStreamPlayer).stream.get_length())
	bookmarks.erase(context)
	next_allowed[context] = clock+REPEAT_GAP
	_weights[context] = 0.0
	if active==context: active = ""

func _record(kind: String,context: String,at: float) -> void:
	events.append({"event":kind,"context":context,"clock":clock,"age":age,"played_seconds":at,"source_seconds":(_voices[context] as AudioStreamPlayer).stream.get_length()})
	if events.size()>128: events.pop_front()

func reset() -> void:
	for id in _voices:
		(_voices[id] as AudioStreamPlayer).stop()
		_weights[id] = 0.0
	active = ""
	desired = ""
	candidate = ""
	stable_seconds = 0.0
	age = 0.0
	presence = 0.0
	next_allowed.clear()
	bookmarks.clear()
