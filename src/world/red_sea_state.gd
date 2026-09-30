class_name ShoreRedSeaState
extends RefCounted

const LEVEL := -114.5
const CENTER := Vector2(0.0,196.0)
const GAIN := 0.68
static var disturbance_clock := -1000.0
static var rise := 0.0
static var agitation := 0.0

static func height(at: Vector3, clock: float) -> float:
	var value := LEVEL+rise
	for wave in ShoreSeaState.WAVES:
		value += sin(at.x*wave.x+at.z*wave.y-clock*0.67*sqrt(9.81*Vector2(wave.x,wave.y).length())+wave.w)*wave.z*GAIN*(1.0+agitation*1.3)
	var age := clock-disturbance_clock
	var radius := Vector2(at.x,at.z).distance_to(CENTER)
	value += 0.3*exp(-pow((radius-age*15.0)/4.0,2.0))*sin(radius*0.65-age*5.0)
	value += sin(radius*0.24-clock*1.8)*0.35*agitation
	return value

static func contains(at: Vector3) -> bool:
	# The excavated walls provide the physical boundary. The radius is outside
	# the wall cross-section at the waterline; no ocean current applies.
	return at.y < LEVEL+rise+14.5 and Vector2(at.x,at.z).distance_to(CENTER)<108.0
