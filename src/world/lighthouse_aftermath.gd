extends RefCounted
## Shared analytic contractions; delayed responses cross the junction both ways.
const JUNCTION_SECTION := 2
const Phrases = preload("res://src/world/hydra_performance.gd")
var performance_stage := "dormant"
var secondary_lateral := PackedFloat32Array([0,0,0,0,0])
var secondary_lateral_velocity := PackedFloat32Array([0,0,0,0,0])
var static_envelope := Vector2.ZERO
var requested := [PackedVector2Array(),PackedVector2Array()]
var held := [PackedVector2Array(),PackedVector2Array()]
var effort := Vector2.ZERO
var angular_speed := Vector2.ZERO
var braking := Vector2.ZERO
var held_tension := Vector2.ZERO
var release_effort := Vector2.ZERO
var _last_speed := Vector2.ZERO
var _last_load := Vector2.ZERO
var clamp_hits := Vector2i.ZERO
var _optics_before := Vector2i(3,0)
var minds := preload("res://src/world/lighthouse_personas.gd").new()
var crown_origins := [Vector3.ZERO,Vector3.ZERO] # Previous rendered nominal pose.
var looking_at_other := Vector2.ZERO
var audible_serial := Vector2i.ZERO # Audio owner acknowledges real source onsets.
var audible_strength := Vector2.ZERO
var active := false
var age := 0.0
var event_id := -1
var event_age := 0.0
var opening := false
var joints := PackedFloat32Array([0,0,0,0,0,0,0,0])
var secondary_joints := PackedFloat32Array([0,0,0,0,0])
var lateral_joints := PackedFloat32Array([0,0,0,0,0,0,0,0])
var joint_velocity := PackedFloat32Array([0,0,0,0,0,0,0,0])
var lateral_velocity := PackedFloat32Array([0,0,0,0,0,0,0,0])
var secondary_velocity := PackedFloat32Array([0,0,0,0,0])
var breath := Vector2.ZERO
var opposition := 0.0
var _accumulator := 0.0
var strain := 0.0
var head_kick := 0.0
var static_amount := 0.0
var light_level := 0.65
var signal_tick := 0
var head_strain := Vector2.ZERO
var head_response := Vector2.ZERO
var head_light := Vector2(0.65,0.65)
var head_red := Vector2.ZERO
var head_departure := Vector2.ZERO
var junction_strain := 0.0
var shared_load := 0.0
var shared_twist := 0.0
var junction_twist := 0.0
var _twist_velocity := 0.0
var _birth_intro := false
var growth_age := -1.0
var growth_seconds := 5.2
var growth := 0.0
var _rng := RandomNumberGenerator.new()
var _event_start := 0.0
var _next_event := 0.0
var _pulses: Array[Vector4] = [] # absolute age, chain, originating joint, impulse

func begin(sequence_seed: int, with_opening: bool) -> void:
	if active: return
	active=true
	_rng.seed=sequence_seed
	minds.configure(sequence_seed)
	_birth_intro=with_opening
	if with_opening:
		_start_event(true)
		_pulses.append(Vector4(0.1,0,6,2.3))
		_pulses.append(Vector4(0.65,0,4,-1.5))
	else: _next_event=_rng.randf_range(4.0,6.0)

func begin_growth(seconds: float) -> void:
	if not active or growth_age>=0.0: return
	growth_age=0.0
	growth_seconds=clampf(seconds,4.0,8.0)
	minds.enter(0,"recoil",2.2); minds.enter(1,"surge",growth_seconds)
	_pulses.append(Vector4(age+0.12,0,JUNCTION_SECTION,-1.8))
	_pulses.append(Vector4(age+0.3,1,0,2.3))
	_pulses.append(Vector4(age+growth_seconds*0.42,1,3,-1.5))
	_pulses.append(Vector4(age+growth_seconds*0.8,1,4,1.2))

func _start_event(first: bool) -> void:
	event_id+=1
	opening=first
	_event_start=0.0 if first else _next_event
	var retained: Array[Vector4]=[]
	for pulse in _pulses:
		if age-pulse.x<16.0: retained.append(pulse)
	_pulses=retained
	var chain := 1 if growth>0.65 and event_id%2==0 else 0
	var origin := _rng.randi_range(2,4)
	var direction := -1.0 if event_id%2==0 else 1.0
	_pulses.append(Vector4(_event_start,chain,origin,direction))
	_pulses.append(Vector4(_event_start+1.7,chain,mini(origin+1,4),-direction*0.72))
	_pulses.append(Vector4(_event_start+3.9,1-chain,3,direction*0.65))
	_next_event=_event_start+_rng.randf_range(6.5,9.0)

static func response(t: float) -> float:
	if t<0.0 or t>16.0: return 0.0
	# Dancer reference: an arc catches near extension, then releases quickly.
	# Time remapping changes the rigid pose timing, never masonry dimensions.
	var phase := t
	if t>0.5 and t<1.05: phase=lerpf(0.5,0.61,smoothstep(0.5,1.05,t))
	elif t>=1.05 and t<1.32: phase=lerpf(0.61,1.32,smoothstep(1.05,1.32,t))
	return (1.0-exp(-phase*7.0))*exp(-phase*0.34)*sin(phase*2.65)

func _pulse_distance(pulse: Vector4, chain: int, joint: int) -> float:
	if int(pulse.y)==chain: return absf(joint-pulse.z)
	return absf(pulse.z-float(JUNCTION_SECTION))+float(joint)+2.0 if chain==1 else pulse.z+absf(joint-float(JUNCTION_SECTION))+2.0

func _joint_response(chain: int, joint: int) -> float:
	var value := 0.0
	for pulse in _pulses:
		var distance := _pulse_distance(pulse,chain,joint)
		var gain := 1.0 if int(pulse.y)==chain else 0.48*growth
		value+=pulse.w*gain*0.65*response(age-pulse.x-distance*0.38)
	var phrase := Phrases.gesture(minds.states[chain],minds.state_age[chain],joint,chain)
	var born := growth_age>=12.5
	var birth := Phrases.opening(age,growth_age,chain,joint) if _birth_intro and not born else 0.0
	var tip := 7 if chain==0 else 4
	var upper := smoothstep(float(tip-3),float(tip),float(joint))
	var seizure := upper*0.65*Phrases.envelope(minds.optical_age[chain],0.055,0.22,0.65) if minds.optics[chain]==minds.STATIC else 0.0
	var release := -upper*0.5*Phrases.envelope(minds.static_release[chain],0.08,0.35,1.2)
	return clampf(seizure+release+value*0.18+(0.24 if born else 0.1)*_breathing(chain,joint)+phrase.x+birth,-1.25,1.25)

func _breathing(chain: int, joint: int) -> float:
	var interrupted := 0.2 if minds.optics[chain]==minds.STATIC else 1.0
	return minds.breathing(chain,float(joint)*0.24)*smoothstep(0.0,1.8,age)*interrupted

static func _spring(position: float, velocity: float, target: float, omega: float, dt: float) -> Vector2:
	# Fixed 120Hz damped angular inertia, with momentum retained at reversals.
	velocity+=((target-position)*omega*omega-1.35*omega*velocity)*dt
	velocity=clampf(velocity,-2.6,2.6)
	position+=velocity*dt
	if absf(position)>1.35:
		position=clampf(position,-1.35,1.35)
		if position*velocity>0: velocity=0.0
	return Vector2(position,velocity)

func advance(delta: float) -> void:
	if not active: return
	_accumulator+=maxf(delta,0.0)
	while _accumulator>=1.0/120.0-0.0000001:
		_accumulator-=1.0/120.0
		_tick(1.0/120.0)

func _tick(delta: float) -> void:
	age+=delta
	if growth_age>=0.0:
		growth_age+=maxf(delta,0.0)
		growth=Phrases.reveal(growth_age,growth_seconds)
	# No post-birth body event scheduler: each mind authors its own motion.
	if growth_age>=12.5: _pulses.clear()
	event_age=age-_event_start
	var next_stage := Phrases.stage(age,growth_age)
	minds.locked=_birth_intro and next_stage!="living"
	if _birth_intro and next_stage!=performance_stage:
		performance_stage=next_stage
		var pair: Array={"disturbance":["panic","avert"],"suppressed_pressure":["pressure","pressure"],"breakout":["recoil","surge"],"struggle":["snap","recoil"],"failed_separation":["pull","pull"],"heavy_recovery":["recovery","withdraw"],"living":["stare","search"]}[next_stage]
		for h in 2: minds.enter(h,pair[h],7.0 if h==0 else 4.3)
		if next_stage=="living": _next_event=age+7.0
	# Snapshot both realized bodies BEFORE either mind advances. No intention,
	# state name, RNG or mutable controller crosses this sensory boundary.
	for h in 2:
		var other := 1-h
		minds.heads[h].senses={} if minds.locked or growth<0.98 else {
			"motion":angular_speed[other]/deg_to_rad(5.5),"strain":held_tension[other],
			"looking":looking_at_other[other],"arrest":minds.optics[other]==minds.BLACK,
			"distress":effort[other] if minds.optics[other]==minds.STATIC else 0.0,
			"release":release_effort[other],"voice":audible_serial[other],
			"voice_strength":audible_strength[other]}
	minds.tick(delta,growth,Vector2(absf(shared_load)*2.0,absf(shared_load)*2.0))
	for h in 2:
		var count := 8 if h==0 else 5
		if requested[h].size()!=count:
			requested[h].resize(count); held[h].resize(count)
		if minds.optics[h]==minds.BLACK and _optics_before[h]!=minds.BLACK:
			for i in count:
				held[h][i]=Vector2(joints[i],lateral_joints[i]) if h==0 else Vector2(secondary_joints[i],secondary_lateral[i])
		_optics_before[h]=minds.optics[h]
		static_envelope[h]=(0.5+0.5*clampf(effort[h],0,1)) if minds.optics[h]==minds.STATIC else 0.0
	breath=Vector2(_breathing(0,4),_breathing(1,2))
	opposition=clampf((minds.drive.x-minds.drive.y)*0.45,-0.4,0.5)*growth
	strain=0.0
	# Every articulated member contributes position and velocity to the shared
	# reaction, so breaths and held gestures couple even between discrete pulses.
	var main_moment := 0.0; var rear_moment := 0.0
	var main_speed := 0.0; var rear_speed := 0.0
	for i in range(JUNCTION_SECTION,8):
		var weight := float(i-JUNCTION_SECTION+1)/21.0
		main_moment+=joints[i]*weight; main_speed+=joint_velocity[i]*weight
	for i in 5:
		var weight := float(i+1)/15.0
		rear_moment+=secondary_joints[i]*weight; rear_speed+=secondary_velocity[i]*weight
	main_moment+=minds.crown_angles[0].y*0.15; rear_moment+=minds.crown_angles[1].y*0.15
	shared_load=clampf((rear_moment-main_moment)*0.34+(rear_speed-main_speed)*0.12,-0.42,0.42)*growth
	shared_twist=clampf((minds.body_yaw.y/deg_to_rad(12)-lateral_joints[JUNCTION_SECTION])*0.18+(minds.body_velocity.y/deg_to_rad(12)-lateral_velocity[JUNCTION_SECTION])*0.05+(minds.crown_angles[1].x-minds.crown_angles[0].x)*0.08,-0.3,0.3)*growth
	var twist := _spring(junction_twist,_twist_velocity,-shared_twist*deg_to_rad(8),3.5,delta)
	junction_twist=twist.x; _twist_velocity=twist.y
	var load := shared_load
	for i in 8:
		var own := _motor(0,i)
		requested[0][i]=own
		var target := own.x+load*exp(-absf(float(i-JUNCTION_SECTION))*0.55)
		var settled := _spring(joints[i],joint_velocity[i],target if i>0 else 0.0,5.0+i*0.3,delta)
		joints[i]=settled.x; joint_velocity[i]=settled.y
		var lateral := own.y+(shared_twist if i==JUNCTION_SECTION else 0.0)
		if not minds.locked and (lateral < -0.65 or lateral > 0.75 or absf(target)>1.35): clamp_hits.x+=1
		settled=_spring(lateral_joints[i],lateral_velocity[i],clampf(lateral,-0.65,0.75),4.4+i*0.3,delta)
		lateral_joints[i]=settled.x; lateral_velocity[i]=settled.y
		strain=maxf(strain,absf(joints[i]))
	for i in 5:
		var own := _motor(1,i)
		requested[1][i]=own
		var settled := _spring(secondary_joints[i],secondary_velocity[i],own.x-load*exp(-float(i)*0.55),5.3+i*0.35,delta)
		secondary_joints[i]=settled.x; secondary_velocity[i]=settled.y
		settled=_spring(secondary_lateral[i],secondary_lateral_velocity[i],own.y-shared_twist*exp(-float(i)*0.55),3.2+i*0.4,delta)
		secondary_lateral[i]=settled.x; secondary_lateral_velocity[i]=settled.y
	_update_effort(delta)
	head_response=Vector2(joints[7]*0.8+joints[6]*0.2,secondary_joints[4]*0.85+secondary_joints[3]*0.15)
	head_strain=Vector2(absf(head_response.x),absf(head_response.y))
	junction_strain=clampf(absf(joints[JUNCTION_SECTION])+absf(secondary_joints[0])*growth*0.45+opposition*0.35,0.0,1.0)
	head_kick=head_response.x
	signal_tick=int(floor(age*11.0))
	for head in 2:
		head_light[head]=[0.82,0.95,0.0,1.25][minds.optics[head]]
		if minds.optics[head]==minds.STATIC: head_light[head]*=0.80+0.20*sin(age*17.0+head*2.7)
		head_red[head]=1.0 if minds.optics[head]==minds.RED else 0.0
		head_departure[head]=head_response[head]*0.25+minds.turn[head]
	static_amount=clampf(strain*1.4,0.0,1.0)
	light_level=head_light.x

func _motor(head: int, joint: int) -> Vector2:
	if minds.locked:
		var side: float=Phrases.gesture(minds.states[head],minds.state_age[head],joint,head).y
		side+=Phrases.opening(age,growth_age,head,joint)*(0.35 if head==0 else 0.55)
		return Vector2(_joint_response(head,joint),side)
	if minds.optics[head]==minds.BLACK: return held[head][joint]
	var result: Vector2=minds.heads[head].trajectory(joint,7 if head==0 else 4)
	result.x+=_breathing(head,joint)*0.12
	if head==0: result.x+=minds.heads[head].steer_pitch*smoothstep(1.0,3.0,float(joint))
	result.y+=_breathing(head,joint+2)*0.06
	# Feasible regions preserve the V4 rig and keep objectives off safety limits.
	if head==1: result.x=clampf(result.x,-0.38,0.65)
	return result

func _update_effort(dt: float) -> void:
	for h in 2:
		var velocities: PackedFloat32Array=joint_velocity if h==0 else secondary_velocity
		var side_velocities: PackedFloat32Array=lateral_velocity if h==0 else secondary_lateral_velocity
		var speed := 0.0
		for i in velocities.size(): speed+=Vector2(velocities[i],side_velocities[i]).length()/float(velocities.size())
		angular_speed[h]=speed*deg_to_rad(5.5)
		braking[h]=lerpf(braking[h],clampf((_last_speed[h]-speed)/dt*0.15,0,1),1-exp(-dt*5))
		var load := absf(shared_load)*2.0+absf(shared_twist)*0.5
		held_tension[h]=lerpf(held_tension[h],clampf(load,0,1),1-exp(-dt*3))
		release_effort[h]=lerpf(release_effort[h],clampf((_last_load[h]-load)/dt*0.2,0,1),1-exp(-dt*4))
		effort[h]=lerpf(effort[h],clampf(speed*0.9+held_tension[h]*0.8+braking[h]*0.35+release_effort[h]*0.25,0,1),1-exp(-dt*6))
		_last_speed[h]=speed; _last_load[h]=load


func telemetry() -> Dictionary:
	return {"effort":[effort.x,effort.y],"angular_speed":[angular_speed.x,angular_speed.y],"braking":[braking.x,braking.y],"held_tension":[held_tension.x,held_tension.y],"release_effort":[release_effort.x,release_effort.y],"clamp_hits":[clamp_hits.x,clamp_hits.y],"requested":requested.map(func(a): return Array(a).map(func(v): return [v.x,v.y])),"performance_stage":performance_stage,"static_envelope":[static_envelope.x,static_envelope.y],"secondary_lateral":Array(secondary_lateral),"personas":minds.telemetry(),"active":active,"age":age,"event_id":event_id,"event_age":event_age,
		"opening":opening,"joints":Array(joints),"lateral_joints":Array(lateral_joints),"secondary_joints":Array(secondary_joints),
		"strain":strain,"head_kick":head_kick,"static":static_amount,"light":light_level,
		"signal_tick":signal_tick,"next_event":_next_event,"growth_age":growth_age,"growth":growth,
		"breath":[breath.x,breath.y],"opposition":opposition,"joint_velocity":Array(joint_velocity),
		"head_strain":[head_strain.x,head_strain.y],"head_response":[head_response.x,head_response.y],
		"head_light":[head_light.x,head_light.y],"junction_strain":junction_strain,"shared_load":shared_load,"shared_twist":shared_twist,"junction_twist":junction_twist}
