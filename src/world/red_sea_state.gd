class_name ShoreRedSeaState
extends RefCounted

const LEVEL := -114.5
const CENTER := Vector2(0.0,196.0)
const GAIN := 1.02
const PHASE_SPEED := 1.05
const CREST_SHARPNESS := 0.18
static var disturbance_clock := -1000.0
static var rise := 0.0
static var rise_velocity := 0.0 # Analytic derivative supplied by the ritual owner.
static var agitation := 0.0

static func height(at: Vector3, clock: float) -> float:
	var value := LEVEL+rise
	var age := clock-disturbance_clock
	# Integrate a two-second speed ramp after awakening. Idle swimming keeps its
	# original wave phase; using clock*agitation would depend on session length.
	var active_age := maxf(age,0.0) if disturbance_clock>=0.0 else 0.0
	var ramp := minf(active_age,2.0)
	var phase_clock := clock*0.67+(PHASE_SPEED-0.67)*(ramp*ramp*ramp/4.0-pow(ramp,4.0)/16.0+maxf(active_age-2.0,0.0))
	for wave in ShoreSeaState.WAVES:
		var phase: float = at.x*wave.x+at.z*wave.y-phase_clock*sqrt(9.81*Vector2(wave.x,wave.y).length())+wave.w
		value += (sin(phase)+CREST_SHARPNESS*agitation*sin(2.0*phase))*wave.z*GAIN*(1.0+agitation*1.3)
	var radius := Vector2(at.x,at.z).distance_to(CENTER)
	value += 0.3*exp(-pow((radius-age*15.0)/4.0,2.0))*sin(radius*0.65-age*5.0)
	value += sin(radius*0.24-clock*1.8)*0.35*agitation
	return value

static func contains(at: Vector3) -> bool:
	# The excavated walls provide the physical boundary. The radius is outside
	# the wall cross-section at the waterline; no ocean current applies.
	return at.y < LEVEL+rise+14.5 and Vector2(at.x,at.z).distance_to(CENTER)<108.0
