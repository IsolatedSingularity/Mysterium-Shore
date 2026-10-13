extends RefCounted
## One intention owner. No reference to another mind, global roles or pair timer.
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
var body_velocity := 0.0
var crown_angles := Vector2.ZERO
var crown_velocity := Vector2.ZERO
var crown_goal := Vector2.ZERO
var _held_crown := Vector2.ZERO
var _held_turn := 0.0
var _held_drive := 0.0
var _rng := RandomNumberGenerator.new()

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
	if action=="search":
		attention_angles=Vector2(_rng.randf_range(0.65,1.15)*(1.0 if hunter else -1.0),_rng.randf_range(-0.12,0.22))
	elif attention_kind=="elsewhere":
		attention_angles=Vector2(_rng.randf_range(0.9,1.45)*(1.0 if hunter else -1.0),0.16)

func _choose(speed: float) -> void:
	# Weighted choices depend only on this head's observations and experience.
	var choices := ["stare","approach","search","avert","pull","brace","distress","escape","arrest"]
	var weights: Array=[4.8,2.8,0.7,0.5,1.8,0.35,0.5,0.3,0.8] if hunter else [0.65,0.3,3.2,2.4,0.3,2.8,1.6,1.5,2.3]
	weights[1]+=minf(stationary/5.0,2.0) if hunter else 0.0
	weights[4]+=load_memory*4.0 if hunter else 0.0
	weights[5]+=load_memory*7.0 if not hunter else 0.0
	weights[6]+=agitation*4.0
	weights[7]+=load_memory*fatigue*8.0
	weights[8]+=fatigue*4.0
	weights[0]+=speed*0.7 if hunter else observed*1.2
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
	enter(selected,duration)

func tick(dt: float, speed: float, player: Vector3, load: float, locked: bool) -> void:
	age+=dt; optical_age+=dt; static_release+=dt
	if speed<0.25: stationary+=dt
	else:
		if stationary>0: last_stationary=stationary
		stationary=0
	remembered_player=player if attention_kind=="player" else remembered_player
	load_memory=lerpf(load_memory,absf(load),1-exp(-dt/1.3))
	agitation=clampf(agitation+dt*(load_memory*0.19+observed*0.025-(0.08 if optical==BLACK else 0.035)),0,1)
	fatigue=clampf(fatigue+dt*((0.055 if optical==STATIC or state=="pull" else 0.0)-(0.1 if optical==BLACK else 0.015)),0,1)
	if not locked:
		# Independent causal interrupts, each with dwell/hysteresis.
		if hunter and speed>1.8 and age>3.0 and attention_kind!="player" and optical!=BLACK: enter("snap",4.4)
		elif not hunter and load_memory>0.36 and age>3.5 and state=="search": enter("brace",6.2+_rng.randf()*2)
		elif load_memory>0.44 and fatigue>0.42 and age>4.0 and state in ["brace","pull"]: enter("escape",6.1)
		elif age>=dwell: _choose(speed)
	if optical!=BLACK: breath_clock+=dt
	if hunter and optical==WHITE and attention_kind=="player":
		steer_pitch=clampf(steer_pitch-pitch_residual*dt*0.75,-0.25,0.52)
	elif optical!=BLACK: steer_pitch=move_toward(steer_pitch,0,dt*0.2)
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
	var weight := float(joint+1)/float(tip+1)
	var t := maxf(0,age-absf(float(joint)-(float(tip-1) if hunter else 1.0))*0.19)
	if optical==STATIC:
		# Broad contractions throughout the episode, not high-frequency shaking.
		var q := t/(1.0+gesture_phase*0.3)
		var first := Phrases.envelope(q,0.35,1.15,2.1)
		var second := Phrases.envelope(q-2.25,0.18,0.9,1.8)
		var third := Phrases.envelope(q-4.35,0.65,1.5,2.5)
		if hunter: return Vector2((0.8*first-0.62*second+0.72*third)*weight,(-0.4*first+0.48*second-0.25*third)*weight)*phrase_scale
		return Vector2((-0.4*first+0.52*second-0.35*third)*weight,(0.6*first-0.38*second+0.65*third)*weight)*phrase_scale
	match state:
		"stare","stalk": return Vector2(0.08*weight,0)
		"approach","pull": return Vector2((0.62 if state=="approach" else 0.84)*smoothstep(0,3.0,t)*weight,-0.35*weight)
		"brace": return Vector2(-0.38*weight,0.58*weight)
		"search": return Vector2(-0.16*weight,(-0.52 if not hunter else 0.38)*sin(minf(PI*0.8,t*0.25))*weight)
		"avert": return Vector2(-0.26*weight,(0.5 if not hunter else -0.45)*smoothstep(0,2.4,t)*weight)
	return Vector2.ZERO

func breathing(delay: float) -> float:
	if optical==BLACK: return 0.0
	return sin((breath_clock-delay)*TAU/(9.7 if hunter else 7.3))*(0.22 if optical==STATIC else 0.5)

static func spring(x: float, v: float, target: float, omega: float, dt: float) -> Vector2:
	v+=((target-x)*omega*omega-1.5*omega*v)*dt
	return Vector2(x+v*dt,v)

func telemetry() -> Dictionary:
	return {"personality":"hunter" if hunter else "withdrawn","state":state,"previous":previous,"age":age,"dwell":dwell,"optical":optical,
		"attention_kind":attention_kind,"attention_angles":[attention_angles.x,attention_angles.y],"agitation":agitation,"fatigue":fatigue,
		"steer_pitch":steer_pitch,"unclamped_crown":[unclamped_crown.x,unclamped_crown.y],"load_memory":load_memory,"transitions":transitions,"rng_state":str(_rng.state),"crown_requested":[crown_goal.x,crown_goal.y],"crown_achieved":[crown_angles.x,crown_angles.y]}

