extends RefCounted
## Authored movement phrases in normalized angular units. The rig integrates
## these targets at 120 Hz; this planner never moves meshes or the camera.
static func envelope(t: float, attack: float, hold: float, release: float) -> float:
	return smoothstep(0.0,attack,t)*(1.0-smoothstep(hold,release,t))

static func reveal(age: float, duration: float) -> float:
	var t := age/duration
	# Pressure leaks a small root, arrests, then ruptures in two rapid releases.
	return 0.12*smoothstep(0.0,0.22,t)+0.64*smoothstep(0.30,0.43,t)+0.24*smoothstep(0.67,1.0,t)

static func stage(age: float, birth: float) -> String:
	if birth<0: return "disturbance" if age<1.7 else "suppressed_pressure"
	if birth<1.56: return "suppressed_pressure"
	if birth<2.3: return "breakout"
	if birth<5.2: return "struggle"
	if birth<8.1: return "failed_separation"
	if birth<12.5: return "heavy_recovery"
	return "living"

static func opening(age: float, birth: float, chain: int, joint: int) -> float:
	var delay := absf(float(joint)-(2.0 if chain==0 else 0.0))*0.095
	if birth<0:
		if chain==1: return 0.0
		return -0.9*envelope(age-delay,0.12,0.42,1.1)+0.75*envelope(age-delay-1.65,0.55,1.15,2.1)
	var t := birth-delay
	var pressure := envelope(t,0.6,1.48,1.72)
	var rupture := envelope(t-1.56,0.12,0.40,1.15)
	var struggle := envelope(t-3.05,0.22,0.65,1.45)
	var pull := envelope(t-5.2,0.85,1.55,1.77)
	var catch := envelope(t-6.95,0.13,0.6,1.8)
	var recovery := envelope(t-8.4,0.65,1.15,4.0)
	var sign := -1.0 if chain==0 else 1.0
	return sign*(-0.7*pressure+1.15*rupture-0.9*struggle+1.1*pull-1.2*catch+0.35*recovery)

static func gesture(state: String, age: float, joint: int, head: int) -> Vector2:
	# Root-led escape, upper-led stalking, separate lateral search. Delayed
	# adjacent links carry the phrase; a common amplitude cannot reproduce it.
	var tip := 7 if head==0 else 4
	var t := age-absf(float(joint)-(float(tip-1) if state in ["snap","stalk","stare"] else 1.0))*0.16
	var weight := float(joint+1)/float(tip+1)
	match state:
		"stalk", "stare": return Vector2(0.12*weight,0.0)
		"approach": return Vector2(0.6*smoothstep(0,1.8,t)*weight,0.0)
		"avert", "search":
			return Vector2(-0.20*weight,(0.75 if head==1 else -0.65)*envelope(t,0.7,2.8,4.0)*weight)
		"withdraw", "recoil": return Vector2(-0.8*envelope(t,0.18 if state=="recoil" else 0.9,1.8,3.8)*weight,0.3*weight)
		"snap", "surge": return Vector2(1.05*envelope(t,0.14,0.5,1.8)*weight,-0.35*envelope(t,0.3,0.8,2.0)*weight)
		"pull": return Vector2(0.85*smoothstep(0,1.4,t),(-0.6 if head==0 else 0.75)*weight)
		"rebound": return Vector2(-0.65*envelope(t,0.2,0.8,3.0)*weight,0.2*weight)
	return Vector2.ZERO
