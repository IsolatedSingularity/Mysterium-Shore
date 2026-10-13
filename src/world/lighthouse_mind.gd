extends RefCounted
## One intention owner; reads a previous-step physical observation, never a mind.
const STATIC := 0
const BLACK := 2
const WHITE := 3
const Phrases = preload("res://src/world/hydra_performance.gd")
var hunter := true
var state := "stare"
var previous := "stare"
var age := 0.0
var dwell := 7.0
var transitions := 0
var optical := WHITE
var optical_age := 0.0
var static_edges := 0
var static_release := 100.0
var stationary := 0.0
var last_stationary := 0.0
var agitation := 0.0
var fatigue := 0.0
var load_memory := 0.0
var observed := 0.0
var gaze_error := 0.0
var attention_kind := "player"
var attention_angles := Vector2.ZERO
var remembered_player := Vector3.ZERO
var gesture_phase := 0.0
var phrase_scale := 1.0
var breath_clock := 0.0
var turn := 0.0
var drive := 0.0
var drive_velocity := 0.0
var body_yaw := 0.0
var steer_pitch := 0.0
var pitch_residual := 0.0
var unclamped_crown := Vector2.ZERO
var aim_residual := Vector2.ZERO
var body_aim := Vector2.ZERO
var body_aim_velocity := Vector2.ZERO
var body_aim_goal := Vector2.ZERO
var body_velocity := 0.0
var crown_angles := Vector2.ZERO
var crown_velocity := Vector2.ZERO
var crown_goal := Vector2.ZERO
var _held_crown := Vector2.ZERO
var _held_turn := 0.0
var _held_drive := 0.0
var _rng := RandomNumberGenerator.new()
var senses := {} # motion, strain, looking, arrest, distress, release, voice
var threat := 0.0
var resentment := 0.0
var curiosity := 0.0
var refractory := 0.0
var burst_rest := 0.0
var reaction_delay := 0.0
var reaction_cause := ""
var decision_cause := "initial"
var reaction_count := 0
var ignored_events := 0
var vocal_intent := "silent"
var vocal_serial := 0
var vocal_age := 100.0
var vocal_duration := 0.0
var vocal_strength := 0.0
var _last_sensed_motion := 0.0
var _last_sensed_release := 0.0
var _last_sensed_voice := 0
var _has_memory := false
var sparse := false
const MEMORY_SECONDS := 18.0
const REACTION_SECONDS := Vector2(0.65,1.8)

func configure(is_hunter: bool, sequence_seed: int) -> void:
	hunter=is_hunter; _rng.seed=sequence_seed
	enter("stare" if hunter else "search",_rng.randf_range(5.0,9.0))

func enter(action: String, duration: float) -> void:
	previous=state; state=action; age=0; dwell=duration; transitions+=1
	phrase_scale=_rng.randf_range(0.82,1.08); gesture_phase=_rng.randf_range(0.0,0.8)
	var mode := WHITE
	if action in ["arrest","withdraw","recovery"]: mode=BLACK
	elif action in ["distress","escape","snap","panic","pressure","surge","recoil","rebound"]: mode=STATIC
	if mode!=optical:
		if optical==STATIC: static_release=0.0
		if mode==STATIC: static_edges+=1
		optical=mode; optical_age=0
	if mode==BLACK:
		# Hold the self-driven goal; springs retain momentum and external load.
		_held_crown=crown_angles; crown_goal=_held_crown
		_held_turn=body_yaw; _held_drive=drive
	attention_kind="player" if action in ["stare","stalk","approach","pull","snap","surge"] else "elsewhere"
	if action=="regard": attention_kind="other"
	if action=="search" and _has_memory and hunter: attention_kind="remembered"
	if not hunter and action=="stare": attention_kind="player"
	if mode==STATIC: burst_rest=maxf(burst_rest,18.0+fatigue*12.0)
	# Breath/effort plans are deterministic events; the audio owner realizes them.
	vocal_intent="silent"
	if action in ["pull","brace","pressure"]: vocal_intent="strain"
	elif action in ["snap","surge","rebound"]: vocal_intent="threat" if hunter else "protest"
	elif action in ["distress","escape","recoil","panic"]: vocal_intent="groan" if hunter else "cry"
	if vocal_intent!="silent":
		vocal_serial+=1; vocal_age=0.0
		vocal_duration=minf(duration,3.2 if hunter else 2.4)
		if vocal_intent=="strain": vocal_duration=minf(duration,5.6)
	if action=="search":
		attention_angles=Vector2(_rng.randf_range(0.65,1.15)*(1.0 if hunter else -1.0),_rng.randf_range(-0.12,0.22))
	elif attention_kind=="elsewhere":
		attention_angles=Vector2(_rng.randf_range(0.9,1.45)*(1.0 if hunter else -1.0),0.16)

func _choose(speed: float) -> void:
	# Weighted choices depend only on this head's observations and experience.
	var choices := ["stare","approach","search","avert","pull","brace","distress","escape","arrest","regard"]
	var weights: Array=[6.8,2.8,0.7,0.5,1.8,0.15,0.5,0.1,1.8,0.6] if hunter else [0.65,0.1,3.2,2.4,0.1,2.8,1.0,0.8,3.3,1.4]
	weights[1]+=minf(stationary/5.0,2.0) if hunter else 0.0
	weights[4]+=load_memory*4.0 if hunter else 0.0
	weights[5]+=load_memory*7.0 if not hunter else 0.0
	weights[6]+=agitation*4.0
	weights[7]+=load_memory*fatigue*8.0
	weights[8]+=fatigue*4.0
	weights[0]+=speed*0.7 if hunter else observed*1.2
	weights[9]+=resentment*2.0+curiosity*3.0
	weights[4]+=resentment*3.0 if hunter else 0.0
	if burst_rest>0 or sparse: weights[6]*=0.04; weights[7]*=0.04
	if sparse: weights[9]=0.0
	for i in choices.size():
		if choices[i]==state: weights[i]*=0.12
		if choices[i]==previous: weights[i]*=0.55
	var total := 0.0
	for value in weights: total+=value
	var draw := _rng.randf()*total
	var selected := "search"
	for i in choices.size():
		draw-=weights[i]
		if draw<=0: selected=choices[i]; break
	var duration := _rng.randf_range(5.5,10.5)
	if selected in ["distress","escape"]: duration=_rng.randf_range(5.2,8.4)
	if selected=="arrest": duration=_rng.randf_range(4.8,8.5)
	if selected=="stare": duration=_rng.randf_range(13.0,22.0) if hunter else _rng.randf_range(3.0,6.0)
	if selected=="arrest": duration=_rng.randf_range(8.0,15.0)
	if selected=="regard": duration=_rng.randf_range(3.5,6.5)
	if sparse: duration*=1.7
	decision_cause="considered_memory"
	enter(selected,duration)

func _perceive(dt: float, locked: bool) -> void:
	if senses.is_empty() or locked: return
	var motion: float=senses.get("motion",0.0)
	var distress: float=senses.get("distress",0.0)
	var release: float=senses.get("release",0.0)
	var voice: int=senses.get("voice",0)
	var strain: float=senses.get("strain",0.0)
	threat=lerpf(threat,clampf(distress+motion*0.55,0,1),1-exp(-dt/(1.1 if distress>threat else MEMORY_SECONDS)))
	resentment=clampf(resentment+dt*(strain*0.11+threat*0.045-0.018),0,1)
	curiosity=clampf(curiosity+dt*(0.04 if senses.get("arrest",false) else -0.025),0,1)
	var stimulus := ""
	if motion>0.36 and _last_sensed_motion<=0.36: stimulus="other_acceleration"
	elif voice!=_last_sensed_voice and senses.get("voice_strength",0.0)>0.04: stimulus="other_distress_voice"
	elif release>0.10 and _last_sensed_release<=0.10: stimulus="other_release"
	elif not hunter and senses.get("looking",0.0)>0.85 and threat>0.25 and state=="regard": stimulus="other_scrutiny"
	elif strain>0.22 and age>4.0 and state in ["stare","approach","search","regard"]: stimulus="other_resistance"
	_last_sensed_motion=motion; _last_sensed_release=release; _last_sensed_voice=voice
	if reaction_cause.is_empty() and not stimulus.is_empty() and refractory<=0 and optical!=BLACK:
		# Some observations receive no response. This choice belongs to this mind.
		if _rng.randf()<(0.80 if not hunter else 0.68):
			reaction_cause=stimulus; reaction_delay=_rng.randf_range(REACTION_SECONDS.x,REACTION_SECONDS.y)
		else: ignored_events+=1; refractory=4.0
	if reaction_cause.is_empty(): return
	reaction_delay-=dt
	if reaction_delay>0 or age<2.5 or optical==BLACK: return
	var cause := reaction_cause
	reaction_cause=""; refractory=9.0+fatigue*8.0
	decision_cause=cause; reaction_count+=1
	if hunter:
		if cause=="other_resistance": enter("pull" if resentment<0.55 or burst_rest>0 else "snap",7.5)
		elif cause=="other_release": enter("regard",5.5)
		elif fatigue>0.55: enter("arrest",11.0)
		else: enter("regard" if burst_rest>0 else "snap",5.8)
	else:
		if cause=="other_release" and resentment>0.20 and burst_rest<=0: enter("rebound",6.5)
		elif threat>0.28 and fatigue>0.30: enter("arrest",10.0)
		elif cause=="other_resistance": enter("brace",8.5)
		elif burst_rest<=0: enter("recoil",6.3)
		else: enter("arrest" if threat>0.2 else "avert",9.5)

func tick(dt: float, speed: float, player: Vector3, load: float, locked: bool) -> void:
	age+=dt; optical_age+=dt; static_release+=dt
	refractory=maxf(0,refractory-dt); burst_rest=maxf(0,burst_rest-dt); vocal_age+=dt
	if speed<0.25: stationary+=dt
	else:
		if stationary>0: last_stationary=stationary
		stationary=0
	if attention_kind=="player": remembered_player=player; _has_memory=true
	load_memory=lerpf(load_memory,absf(load),1-exp(-dt/1.3))
	agitation=clampf(agitation+dt*(load_memory*0.19+observed*0.025-(0.08 if optical==BLACK else 0.035)),0,1)
	fatigue=clampf(fatigue+dt*((0.055 if optical==STATIC or state=="pull" else 0.0)-(0.1 if optical==BLACK else 0.015)),0,1)
	if not locked:
		_perceive(dt,locked)
		# Independent causal interrupts, each with dwell/hysteresis.
		if hunter and speed>1.8 and age>3.0 and attention_kind!="player" and optical!=BLACK and burst_rest<=0 and not sparse:
			decision_cause="player_motion"; enter("snap",5.8)
		elif not hunter and load_memory>0.36 and age>3.5 and state=="search": enter("brace",6.2+_rng.randf()*2)
		elif load_memory>0.44 and fatigue>0.42 and age>4.0 and state in ["brace","pull"]: enter("escape",6.1)
		elif age>=dwell: _choose(speed)
	vocal_strength=0.0 if optical==BLACK else Phrases.envelope(vocal_age,0.35,vocal_duration*0.65,vocal_duration)*clampf(0.3+load_memory+agitation*0.3,0,1)
	if optical!=BLACK: breath_clock+=dt
	# The pose owner reports actual seat-space aim error for BOTH minds.
	# Slow integral steering moves the low/mid/upper chain; crowns finish the aim.
	# BLACK retains its physical pose while the shared load can still carry it.
	if not locked and optical!=BLACK and not sparse:
		body_aim_goal+=aim_residual*dt*0.65
		body_aim_goal.x=clampf(body_aim_goal.x,deg_to_rad(-65),deg_to_rad(65))
		body_aim_goal.y=clampf(body_aim_goal.y,deg_to_rad(-23),deg_to_rad(23))
		for axis in 2:
			var response := spring(body_aim[axis],body_aim_velocity[axis],body_aim_goal[axis],1.3 if hunter else 1.7,dt)
			body_aim[axis]=response.x; body_aim_velocity[axis]=response.y
	var motor := trajectory(4,7 if hunter else 4)
	var target := motor.x
	var yaw := motor.y*deg_to_rad(12)
	if optical==BLACK: target=_held_drive; yaw=_held_turn
	turn=motor.y if optical!=BLACK else _held_turn/deg_to_rad(12)
	var v := spring(drive,drive_velocity,target,2.3 if hunter else 3.2,dt)
	drive=v.x; drive_velocity=v.y
	v=spring(body_yaw,body_velocity,yaw,1.8,dt); body_yaw=v.x; body_velocity=v.y
	if optical==BLACK: crown_goal=_held_crown
	for axis in 2:
		v=spring(crown_angles[axis],crown_velocity[axis],crown_goal[axis],2.7,dt)
		crown_angles[axis]=v.x; crown_velocity[axis]=v.y

func trajectory(joint: int, tip: int) -> Vector2:
	if optical==BLACK: return Vector2.ZERO
	var along := float(joint)/float(tip)
	# Low/middle members carry intention as well as the tip. Different actions
	# originate at the crown, middle or rooted lower articulation.
	var weight := 0.55+0.45*sin(along*PI*0.65)
	var origin := float(tip-1) if state in ["snap","stare","regard"] else (float(tip)*0.5 if state in ["distress","recoil"] else 1.0)
	var t := maxf(0,age-absf(float(joint)-origin)*(0.38 if hunter else 0.27))
	if optical==STATIC:
		var q := t/(1.0+gesture_phase*0.3)
		var phrase := Vector2.ZERO
		match state:
			"snap","surge": # hesitation, committed extension, caught recovery
				phrase=Vector2(0.85,-0.38)*Phrases.envelope(q-0.65,0.22,1.4,3.8)+Vector2(-0.24,0.18)*Phrases.envelope(q-3.0,0.7,1.2,2.8)
			"recoil": # brief upper refusal followed by a long root-led brace
				phrase=Vector2(-0.36,0.63)*Phrases.envelope(q,0.25,1.1,3.7)+Vector2(0.30,-0.20)*Phrases.envelope(q-3.5,1.2,2.0,3.4)
			"rebound","escape": # load gathers slowly, slips, then remains extended
				phrase=Vector2(-0.30,0.38)*Phrases.envelope(q,1.6,2.0,2.6)+Vector2(0.56,-0.46)*Phrases.envelope(q-2.2,0.3,3.0,4.6)
			_: # sustained struggle with an interrupted arc, not three equal pulses
				var contract := Phrases.envelope(q,0.85,2.5,4.1)
				var release := Phrases.envelope(q-3.4,0.4,1.6,3.7)
				phrase=Vector2(0.72*contract-0.60*release,-0.30*contract+0.44*release) if hunter else Vector2(-0.34*contract+0.53*release,0.60*contract-0.42*release)
		return phrase*weight*phrase_scale*1.35
	match state:
		"stare","stalk":
			var study := Phrases.envelope(t,3.2,6.0,10.0)
			return Vector2((0.12+0.52*study)*weight,(0.22 if hunter else -0.42)*study*(0.65-along))
		"approach","pull":
			var reach := smoothstep(0,3.6,t)-0.4*smoothstep(5.8,8.8,t)
			return Vector2((0.8 if state=="approach" else 1.0)*reach*weight,-0.56*weight*reach)
		"brace": return Vector2(-0.62*weight,0.72*smoothstep(0,2.4,t)*weight)
		"regard": return Vector2(-0.1*weight,(0.28 if hunter else -0.32)*smoothstep(0,2.6,t)*weight)
		"search": return Vector2(-0.32*weight,(-0.75 if not hunter else 0.6)*(smoothstep(0,3.5,t)-1.5*smoothstep(5.5,9.5,t))*weight)
		"avert": return Vector2(-0.48*weight,(0.85 if not hunter else -0.65)*smoothstep(0,2.4,t)*weight)
	return Vector2.ZERO

func breathing(delay: float) -> float:
	if optical==BLACK: return 0.0
	return sin((breath_clock-delay)*TAU/(9.7 if hunter else 7.3))*(0.22 if optical==STATIC else 0.5)

static func spring(x: float, v: float, target: float, omega: float, dt: float) -> Vector2:
	v+=((target-x)*omega*omega-1.5*omega*v)*dt
	return Vector2(x+v*dt,v)

func telemetry() -> Dictionary:
	return {"personality":"hunter" if hunter else "withdrawn","state":state,"previous":previous,"age":age,"dwell":dwell,"optical":optical,
		"senses":senses.duplicate(),"threat":threat,"resentment":resentment,"curiosity":curiosity,"refractory":refractory,"burst_rest":burst_rest,"reaction_cause":reaction_cause,"reaction_delay":reaction_delay,"decision_cause":decision_cause,"reaction_count":reaction_count,"ignored_events":ignored_events,
		"remembered_player":[remembered_player.x,remembered_player.y,remembered_player.z],"vocal_intent":vocal_intent,"vocal_serial":vocal_serial,"vocal_age":vocal_age,"vocal_strength":vocal_strength,
		"attention_kind":attention_kind,"attention_angles":[attention_angles.x,attention_angles.y],"agitation":agitation,"fatigue":fatigue,
		"body_aim":[body_aim.x,body_aim.y],"aim_residual":[aim_residual.x,aim_residual.y],"steer_pitch":steer_pitch,"unclamped_crown":[unclamped_crown.x,unclamped_crown.y],"load_memory":load_memory,"transitions":transitions,"rng_state":str(_rng.state),"crown_requested":[crown_goal.x,crown_goal.y],"crown_achieved":[crown_angles.x,crown_angles.y]}

