extends SceneTree
var failures := []
var checks := 0
const Rig = preload("res://src/world/lighthouse_aftermath.gd")
const Mind = preload("res://src/world/lighthouse_mind.gd")
func check(ok: bool, why: String) -> void:
	checks+=1
	if not ok: failures.append(why); push_error(why)
func rig() -> RefCounted:
	var r=Rig.new(); r.begin(711,false); r.growth_age=20; r.growth=1
	return r
func _initialize() -> void:
	var r=rig()
	var untouched: Dictionary=r.minds.heads[1].telemetry().duplicate(true)
	r.minds.enter(0,"distress",8)
	check(r.minds.heads[1].telemetry()==untouched,"changing Hunter does not mutate Withdrawn decisions or RNG")
	r.minds.enter(1,"arrest",20)
	for i in 360: r.advance(1.0/120.0)
	var own: PackedVector2Array=r.requested[1].duplicate()
	var carried: PackedFloat32Array=r.secondary_joints.duplicate()
	var motor_range := 0.0
	var low := INF; var high := -INF
	for i in 480:
		r.advance(1.0/120.0)
		check(r.requested[1]==own,"black self-generated targets held after braking")
		low=minf(low,r.requested[0][6].x); high=maxf(high,r.requested[0][6].x)
		motor_range=maxf(motor_range,absf(r.secondary_joints[0]-carried[0]))
	check(high-low>0.4,"STATIC has substantial sustained motion after onset")
	check(motor_range>0.001,"BLACK remains passively carried by changing shared load")
	check(r.minds.breathing(1,0)==0,"black suppresses breathing")
	r.minds.enter(0,"arrest",30)
	for i in 900: r.advance(1.0/120.0)
	var peak := 0.0
	for v in r.joint_velocity: peak=maxf(peak,absf(v))
	for v in r.secondary_velocity: peak=maxf(peak,absf(v))
	check(peak<0.005,"both arrested heads settle without perpetual-motion drive")
	var a=Mind.new(); var b=Mind.new()
	a.configure(true,711); b.configure(false,8630)
	a.enter("stare",30); b.enter("search",30)
	check(a.attention_kind=="player" and b.attention_kind=="elsewhere" and absf(b.attention_angles.x)>0.6,"WHITE selects materially different directions")
	var moving=Mind.new(); var still=Mind.new()
	for m in [moving,still]: m.configure(true,711); m.enter("search",20)
	for i in 480:
		moving.tick(1.0/120.0,3.0,Vector3.ZERO,0,false)
		still.tick(1.0/120.0,0.0,Vector3.ZERO,0,false)
	check(moving.attention_kind=="player" and still.attention_kind=="elsewhere","player walking causes forceful reacquisition, still input does not")
	var reference=rig()
	for i in 3600: reference.advance(1.0/120.0)
	for rate in [30,60,144]:
		var other=rig()
		for i in rate*30: other.advance(1.0/float(rate))
		check(other.minds.telemetry()==reference.minds.telemetry(),"mind reproducibility at "+str(rate))
		check(other.joints==reference.joints and other.secondary_joints==reference.secondary_joints,"achieved rig reproducibility at "+str(rate))
	var file=FileAccess.open("res://artifacts/qa/hydra-v5/agency.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,"static_range":high-low,"passive_displacement":motor_range,"black_settled_speed":peak},"  "))
	print("AGENCY_", "PASS" if failures.is_empty() else "FAIL", " checks=",checks," failures=",failures)
	quit(0 if failures.is_empty() else 2)

