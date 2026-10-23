extends Node3D
## Provisional recorded biological gestures, source-local; R6 owns final mix.
var kind := ""
var body: AudioStreamPlayer3D
var tail: AudioStreamPlayer3D
var age := 0.0
var next_gesture := 0.0
var sequence := 0
var collected := false
var played: Array = []
var bank: Dictionary = {}

func configure(organ: Node3D, id: String) -> void:
	kind=id
	name="ProvisionalOrganVoice"
	var prefix:="eye" if id=="amber" else "brain"
	var gesture:="search" if id=="amber" else "pressure"
	for key in [gesture+"-1",gesture+"-2",gesture+"-3","tension" if id=="amber" else "release","pickup"]:
		bank[key]=load("res://assets/audio/organs/"+prefix+"-"+key+".wav")
	body=_voice("BiologicalMotion",-6.0)
	tail=_voice("Acquisition",-2.0)
	organ.phase_event.connect(_phase)

func _voice(label: String, gain: float) -> AudioStreamPlayer3D:
	var voice:=AudioStreamPlayer3D.new()
	voice.name=label;voice.bus="Hollow";voice.unit_size=2.4;voice.max_distance=16
	voice.volume_db=gain;voice.max_db=0;voice.max_polyphony=1
	voice.attenuation_filter_cutoff_hz=5500
	add_child(voice)
	return voice

func _process(delta: float) -> void:
	age+=delta

func _phase(phase: StringName, _region: int, strength: float) -> void:
	if phase==&"pickup":
		if collected:return
		collected=true;body.stop()
		tail.stream=bank.pickup;tail.play()
		played.append({"phase":phase,"age":age,"stem":"pickup"})
		return
	if phase==&"cessation":
		body.stop() # Keep only the single finite pickup tail when the mesh is hidden.
		return
	if collected or age<next_gesture or body.playing:return
	var key:=""
	if kind=="amber":
		if phase==&"gaze_onset" and strength>.12:
			key="search-"+str(sequence%3+1)
		elif phase==&"tension":key="tension"
	elif phase==&"pressure_onset":key="pressure-"+str(sequence%3+1)
	elif phase==&"pressure_release" and sequence%3==0:key="release"
	if key.is_empty():return
	sequence+=1
	body.stream=bank[key];body.pitch_scale=1.0
	body.volume_db=-6.0+linear_to_db(clampf(strength,.45,1.0))
	body.play()
	next_gesture=age+(1.3 if kind=="amber" else 2.1)+float(sequence%4)*.37
	played.append({"phase":phase,"age":age,"stem":key})
	# Bounded diagnostic history, independent of lifetime playback.
	if played.size()>32:played.pop_front()
