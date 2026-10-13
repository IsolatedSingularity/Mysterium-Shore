extends RefCounted
## One seeded event timeline. No noise clocks in the pose, lamp or sound owners.
## Rigid joints receive delayed underdamped impulse responses, not random angles.
var active := false
var age := 0.0
var event_id := -1
var event_age := 0.0
var opening := false
var joints := PackedFloat32Array([0,0,0,0,0,0,0,0])
var strain := 0.0
var head_kick := 0.0
var static_amount := 0.0
var light_level := 0.65
var signal_tick := 0
var _rng := RandomNumberGenerator.new()
var _event_start := 0.0
var _next_event := 0.0
var _pulses: Array[Vector3] = [] # time, originating joint, signed impulse

func begin(sequence_seed: int, with_opening: bool) -> void:
	if active: return
	active=true
	_rng.seed=sequence_seed
	if with_opening: _start_event(true)
	else: _next_event=_rng.randf_range(14.0,24.0)

func _start_event(first: bool) -> void:
	event_id+=1
	opening=first
	_event_start=0.0 if first else _next_event
	_pulses.clear()
	if first:
		_pulses.assign([Vector3(0,3,1.0),Vector3(0.63,5,-0.8),Vector3(2.05,2,0.85),Vector3(2.34,6,0.55)])
	else:
		var origin := _rng.randi_range(2,5)
		var direction := -1.0 if _rng.randf()<0.5 else 1.0
		_pulses.append(Vector3(0,origin,direction*_rng.randf_range(0.6,0.85)))
		_pulses.append(Vector3(_rng.randf_range(0.55,1.65),mini(origin+1,6),-direction*0.5))
	_next_event=_event_start+8.0+_rng.randf_range(14.0,25.0)

func advance(delta: float) -> void:
	if not active: return
	age+=maxf(delta,0.0)
	while age>=_next_event: _start_event(false)
	event_age=age-_event_start
	strain=0.0
	for i in 8:
		var value := 0.0
		for pulse in _pulses:
			var t := event_age-pulse.x-absf(float(i)-pulse.y)*0.16
			if t>=0.0 and t<8.0:
				# Analytic response avoids integration instability at variable FPS.
				value+=pulse.z*(1.0-exp(-t*24.0))*exp(-t*1.05)*sin(t*4.6)
		joints[i]=clampf(value,-1.0,1.0) if i>0 else 0.0
		strain=maxf(strain,absf(joints[i]))
	# A short crown recoil follows the wave arriving at the upper masonry.
	head_kick=joints[7]*0.75+joints[6]*0.25
	signal_tick=int(floor(age*14.0))
	var cell := fposmod(sin(float(signal_tick+event_id*71)*12.9898)*43758.5453,1.0)
	static_amount=clampf(strain*1.7,0.0,1.0)
	light_level=0.65
	if strain>0.08:
		if cell<0.16: light_level=0.025
		elif cell>0.81: light_level=1.3
		else: light_level=0.35+cell*0.55

func telemetry() -> Dictionary:
	return {"active":active,"age":age,"event_id":event_id,"event_age":event_age,
		"opening":opening,"joints":Array(joints),"strain":strain,"head_kick":head_kick,
		"static":static_amount,"light":light_level,"signal_tick":signal_tick,"next_event":_next_event}
