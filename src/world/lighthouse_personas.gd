extends RefCounted
## Two bounded minds. Physical identity survives brief contests of dominance.
## No runtime randomness, camera compensation or animation of mesh dimensions.
const STATIC := 0
const RED := 1
const BLACK := 2
const WHITE := 3
var states := ["stalk", "avert"]
var previous := ["stare", "withdraw"]
var state_age := Vector2.ZERO
var dwell := Vector2(8.5, 4.6)
var transitions := Vector2i.ZERO
var optics := Vector2i(WHITE, STATIC)
var optical_age := Vector2.ZERO
var stationary := 0.0
var last_stationary := 0.0
var resumed := false
var speed := 0.0
var direction := Vector3.ZERO
var player_position := Vector3.ZERO
var player_forward := Vector3.FORWARD
var _observed := false
var _last_position := Vector3.ZERO
var gaze_error := Vector2.ZERO
var observed := Vector2.ZERO
var attention := [Vector3.ZERO, Vector3.ZERO]
var _attention_valid := false
var gesture := Vector2.ZERO
var turn := Vector2.ZERO
var drive := Vector2.ZERO
var drive_velocity := Vector2.ZERO
var body_yaw := Vector2.ZERO
var body_velocity := Vector2.ZERO
var crown_angles := [Vector2.ZERO, Vector2.ZERO]
var crown_velocity := [Vector2.ZERO, Vector2.ZERO]
var crown_goal := [Vector2.ZERO, Vector2.ZERO]
var breath_clock := Vector2.ZERO
var tension := 0.0
var conflict_age := -1.0
var conflict_wait := 0.0
var conflict_count := 0
var counterpull := 0.0
var reversal_left := 0.0
var dominant := 0
var locked := false
var static_edges := Vector2i.ZERO
var static_release := Vector2(100,100)

func observe(delta: float, position: Vector3, forward: Vector3) -> void:
	if delta<=0.0: return
	var travel := position-_last_position
	var velocity := travel/maxf(delta,0.0001)
	# Relocations are not a player startling the heads by walking away.
	if not _observed or travel.length()>3.0: velocity=Vector3.ZERO
	_last_position=position; _observed=true
	player_position=position; player_forward=forward
	speed=Vector2(velocity.x,velocity.z).length()
	direction=velocity.normalized() if speed>0.25 else Vector3.ZERO
	if not _attention_valid:
		attention=[position,position]; _attention_valid=true

func enter(head: int, state: String, duration: float) -> void:
	previous[head]=states[head]; states[head]=state
	state_age[head]=0; dwell[head]=duration; transitions[head]+=1

func _select(head: int) -> void:
	var dominant_head := head==dominant
	var count: int=transitions[head]
	match states[head]:
		"stalk": enter(head,"approach" if stationary>3.0 else "stare",4.8 if dominant_head else 3.2)
		"approach": enter(head,"stare",5.4 if dominant_head else 2.8)
		"stare":
			if not dominant_head or observed[head]>0.75 or gaze_error[head]>0.7: enter(head,"recoil",2.5+head*0.7)
			else: enter(head,"avert",3.3)
		"avert", "search": enter(head,"withdraw" if count%2==0 else "snap",3.6 if count%2==0 else 2.6)
		"idle", "recovery": enter(head,"stalk" if dominant_head else "search",7.8 if dominant_head else 4.3)
		"withdraw": enter(head,"snap",2.6+head*0.4)
		"snap", "recoil", "rebound", "surge": enter(head,"idle" if count%3==0 else ("stalk" if dominant_head else "search"),5.3+float(count%4)*0.73)

func tick(dt: float, growth: float, strain: Vector2, opening_age: float = -1.0) -> void:
	resumed=false
	if speed<0.25:
		stationary+=dt
	else:
		if stationary>6.0: resumed=true; last_stationary=stationary
		stationary=0.0
		for h in 2:
			# Deliberate head leads the player's path; resistant head remembers where
			# the player was, then re-acquires only after its own held gesture.
			if h==dominant: attention[h]=attention[h].lerp(player_position+direction*3.0,1-exp(-dt/1.4))
			elif states[h] in ["snap","stalk"]: attention[h]=attention[h].lerp(player_position,1-exp(-dt/0.45))
	if speed<0.25:
		for h in 2:
			if h==dominant or states[h]=="snap": attention[h]=attention[h].lerp(player_position,1-exp(-dt/1.2))
	conflict_wait+=dt if growth>=0.98 else 0.0
	reversal_left=maxf(0.0,reversal_left-dt)
	dominant=1 if reversal_left>0 else 0
	tension=move_toward(tension,clampf(absf(strain.x-strain.y)*0.5+stationary/22.0+absf(turn.x-turn.y)*0.25,0,1),dt*0.14)
	if not locked and conflict_age<0 and growth>=0.98 and conflict_wait>10.0 and (tension>0.55 or conflict_wait>17.0):
		conflict_age=0; conflict_wait=0; conflict_count+=1
		enter(dominant,"pull",4.2); enter(1-dominant,"withdraw",4.9)
	if conflict_age>=0:
		conflict_age+=dt
		# Slow extension, a held demand, fast failed release, heavy overshoot.
		counterpull=smoothstep(0.0,2.3,conflict_age)*(1-smoothstep(3.6,4.3,conflict_age))
		if conflict_age>4.3: counterpull=-0.55*sin(minf(PI,(conflict_age-4.3)*PI/2.7))
		if conflict_age>=4.2 and states[dominant]=="pull":
			enter(dominant,"rebound",3.3); enter(1-dominant,"snap",4.0)
		if conflict_age>=7.5:
			conflict_age=-1; counterpull=0; reversal_left=9.0; tension=0.0
			enter(1,"stalk",8.8); enter(0,"withdraw",3.5)
	for h in 2:
		state_age[h]+=dt; optical_age[h]+=dt
		breath_clock[h]+=dt*(1.0+0.12*tension*(1 if h==0 else -1))
		if not locked and resumed and conflict_age<0 and state_age[h]>2.0: enter(h,"approach" if h==dominant else "recoil",4.5 if h==dominant else 3.2)
		elif not locked and state_age[h]>=dwell[h] and conflict_age<0: _select(h)
		var target := 0.0
		var sideways := 0.0
		var optical := STATIC
		match states[h]:
			"stalk", "stare": target=0.12; optical=WHITE
			"approach": target=0.65*smoothstep(0,3.1,state_age[h]); optical=WHITE
			"avert", "search": target=-0.20; sideways=0.85 if h==1 else -0.65; optical=STATIC
			"withdraw": target=-0.62; sideways=1.0 if h==1 else -0.8; optical=BLACK
			"recoil": target=-0.85; sideways=0.4 if h==1 else -0.4; optical=BLACK
			"snap": target=0.40; optical=STATIC if state_age[h]<1.2 else WHITE
			"pull": target=0.92; sideways=-0.75 if h==0 else 0.9; optical=RED if conflict_count%3==2 else STATIC
			"rebound": target=-0.35; optical=STATIC
			"surge": target=1.05; sideways=0.65; optical=RED
		if states[h] in ["idle","recovery"]: target=-0.12; optical=WHITE if h==dominant else BLACK
		if states[h]=="pressure": target=-0.7; optical=STATIC
		if states[h]=="panic": target=0.85; optical=STATIC
		static_release[h]+=dt
		if optical!=optics[h] and optical_age[h]>=1.2:
			if optics[h]==STATIC: static_release[h]=0.0
			if optical==STATIC: static_edges[h]+=1
			optics[h]=optical; optical_age[h]=0
		gesture[h]=target; turn[h]=move_toward(turn[h],sideways,dt*(0.85 if states[h]=="snap" else 0.32))
		var settled := spring(drive[h],drive_velocity[h],target,2.3 if h==0 else 3.7,dt)
		drive[h]=settled.x; drive_velocity[h]=settled.y
		settled=spring(body_yaw[h],body_velocity[h],turn[h]*deg_to_rad(12),1.5,dt)
		body_yaw[h]=settled.x; body_velocity[h]=settled.y
		for axis in 2:
			settled=spring(crown_angles[h][axis],crown_velocity[h][axis],crown_goal[h][axis],2.0 if h==0 else 3.2,dt)
			crown_angles[h][axis]=settled.x; crown_velocity[h][axis]=settled.y

static func spring(x: float, v: float, target: float, omega: float, dt: float) -> Vector2:
	v+=((target-x)*omega*omega-1.5*omega*v)*dt
	return Vector2(x+v*dt,v)

func breathing(head: int, delay: float) -> float:
	# Primary: slow inhalation, suspended contraction, weighty exhale, rest.
	# Secondary: uneven double inhalation interrupted by a held refusal to exhale.
	var t := fposmod(breath_clock[head]-delay+30.0,8.8 if head==0 else 6.7)
	if head==0:
		if t<3.5: return lerpf(-0.55,0.75,smoothstep(0,3.5,t))
		if t<4.9: return 0.75
		if t<7.3: return lerpf(0.75,-0.55,smoothstep(4.9,7.3,t))
		return -0.55
	if t<1.5: return lerpf(-0.65,0.5,smoothstep(0,1.5,t))
	if t<2.2: return lerpf(0.5,0.1,smoothstep(1.5,2.2,t))
	if t<3.2: return lerpf(0.1,0.9,smoothstep(2.2,3.2,t))
	if t<4.4: return 0.9
	return lerpf(0.9,-0.65,smoothstep(4.4,6.7,t))

func telemetry() -> Dictionary:
	return {"static_edges":[static_edges.x,static_edges.y],"static_release":[static_release.x,static_release.y],"states":states.duplicate(),"previous":previous.duplicate(),"state_age":[state_age.x,state_age.y],
		"optics":[optics.x,optics.y],"optical_age":[optical_age.x,optical_age.y],"dominant":dominant,
		"stationary":stationary,"last_stationary":last_stationary,"speed":speed,"tension":tension,
		"conflict_age":conflict_age,"conflict_count":conflict_count,"reversal_left":reversal_left,
		"drive":[drive.x,drive.y],"turn":[turn.x,turn.y],"gaze_error":[gaze_error.x,gaze_error.y]}
