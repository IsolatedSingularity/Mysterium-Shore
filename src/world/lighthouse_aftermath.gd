extends RefCounted
## Shared analytic contractions; delayed responses cross the junction both ways.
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
var growth_age := -1.0
var growth_seconds := 26.0
var growth := 0.0
var _rng := RandomNumberGenerator.new()
var _event_start := 0.0
var _next_event := 0.0
var _pulses: Array[Vector4] = [] # absolute age, chain, originating joint, impulse

func begin(sequence_seed: int, with_opening: bool) -> void:
	if active: return
	active=true
	_rng.seed=sequence_seed
	if with_opening: _start_event(true)
	else: _next_event=_rng.randf_range(4.0,6.0)

func begin_growth(seconds: float) -> void:
	if not active or growth_age>=0.0: return
	growth_age=0.0
	growth_seconds=clampf(seconds,22.0,34.0)
	_pulses.append(Vector4(age+0.2,0,4,0.95))
	_pulses.append(Vector4(age+4.5,1,1,-1.0))
	_pulses.append(Vector4(age+11.0,1,3,1.05))
	_pulses.append(Vector4(age+19.0,1,4,-0.9))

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
	return absf(pulse.z-4.0)+float(joint)+2.0 if chain==1 else pulse.z+absf(joint-4.0)+2.0

func _joint_response(chain: int, joint: int) -> float:
	var value := 0.0
	for pulse in _pulses:
		var distance := _pulse_distance(pulse,chain,joint)
		var gain := 1.0 if int(pulse.y)==chain else 0.48*growth
		value+=pulse.w*gain*0.65*response(age-pulse.x-distance*0.38)
	return clampf(value+0.78*_breathing(chain,joint),-1.25,1.25)

func _breathing(chain: int, joint: int) -> float:
	# Dancer's circulating arc, arrested extension, then quick staggered release.
	# Every masonry section stays rigid; only its joint rotates.
	var phase := fposmod(age-float(joint)*0.24-float(chain)*0.95+30.0,5.2)/5.2
	var wave := -0.85
	if phase<0.40: wave=lerpf(-0.85,1.0,smoothstep(0.0,0.40,phase))
	elif phase<0.46: wave=1.0
	elif phase<0.72: wave=lerpf(1.0,-0.85,smoothstep(0.46,0.72,phase))
	return wave*smoothstep(0.0,1.8,age)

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
		growth=clampf(growth_age/growth_seconds,0.0,1.0)
	while age>=_next_event: _start_event(false)
	event_age=age-_event_start
	breath=Vector2(_breathing(0,4),_breathing(1,2))
	opposition=pow(0.5+0.5*sin(age*TAU/7.4),2.0)*growth
	strain=0.0
	for i in 8:
		var settled := _spring(joints[i],joint_velocity[i],_joint_response(0,i) if i>0 else 0.0,5.0+i*0.3,delta)
		joints[i]=settled.x; joint_velocity[i]=settled.y
		# Delayed lateral follow-through gives the body wave a second plane.
		var lateral := 0.0
		if i>1:
			for pulse in _pulses:
				var gain := 1.0 if int(pulse.y)==0 else 0.48*growth
				lateral+=pulse.w*gain*0.32*response(age-pulse.x-0.65-_pulse_distance(pulse,0,i)*0.44)
			lateral+=0.22*_breathing(0,i+2)+0.36*opposition*float(i-1)/6.0
		settled=_spring(lateral_joints[i],lateral_velocity[i],clampf(lateral,-0.65,0.75),4.4+i*0.3,delta)
		lateral_joints[i]=settled.x; lateral_velocity[i]=settled.y
		strain=maxf(strain,absf(joints[i]))
	for i in 5:
		var settled := _spring(secondary_joints[i],secondary_velocity[i],_joint_response(1,i),5.3+i*0.35,delta)
		secondary_joints[i]=settled.x; secondary_velocity[i]=settled.y
	head_response=Vector2(joints[7]*0.8+joints[6]*0.2,secondary_joints[4]*0.85+secondary_joints[3]*0.15)
	head_strain=Vector2(absf(head_response.x),absf(head_response.y))
	junction_strain=clampf(absf(joints[4])+absf(secondary_joints[0])*growth*0.45+opposition*0.35,0.0,1.0)
	head_kick=head_response.x
	signal_tick=int(floor(age*11.0))
	for head in 2:
		var tick := int(floor((age-head*0.73)*11.0))
		var cell := fposmod(sin(float(tick+head*137+event_id*71)*12.9898)*43758.5453,1.0)
		head_light[head]=0.52+head*0.08
		if head_strain[head]>0.09: head_light[head]=0.04 if cell<0.17 else (1.35 if cell>0.76 else 0.35+cell*0.5)
		head_red[head]=head_strain[head]*0.7 if cell>0.92 else 0.0
		head_departure[head]=head_response[head]*0.9+0.15*sin((age-head*1.8)*0.55)*head_strain[head]
	static_amount=clampf(strain*1.4,0.0,1.0)
	light_level=head_light.x

func telemetry() -> Dictionary:
	return {"active":active,"age":age,"event_id":event_id,"event_age":event_age,
		"opening":opening,"joints":Array(joints),"lateral_joints":Array(lateral_joints),"secondary_joints":Array(secondary_joints),
		"strain":strain,"head_kick":head_kick,"static":static_amount,"light":light_level,
		"signal_tick":signal_tick,"next_event":_next_event,"growth_age":growth_age,"growth":growth,
		"breath":[breath.x,breath.y],"opposition":opposition,"joint_velocity":Array(joint_velocity),
		"head_strain":[head_strain.x,head_strain.y],"head_response":[head_response.x,head_response.y],
		"head_light":[head_light.x,head_light.y],"junction_strain":junction_strain}
