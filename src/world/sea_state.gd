class_name ShoreSeaState
extends RefCounted

## The same six wave components are supplied to the water shader. Boat, swimmer
## and rain sample this clock/height, rather than running separate bob animations.
const LEVEL := -3.72
const WAVES := [Vector4(0.105,0.036,0.62,0.0),Vector4(0.047,-0.092,0.32,1.7),Vector4(-0.211,0.079,0.16,3.1),Vector4(0.337,0.153,0.085,0.8),Vector4(-0.63,0.41,0.042,2.2),Vector4(0.91,0.57,0.024,4.3)]

static func height(at: Vector3, clock: float, wind: float) -> float:
	var road := sin(at.z*0.031)*4.3+sin(at.z*0.078+0.6)*1.15
	var beach := smoothstep(-40.0,-12.0,at.x-road)
	var gain := (0.65+wind*0.65)*(1.0-beach*0.58)
	var value := LEVEL
	for wave in WAVES:
		var speed := sqrt(9.81*Vector2(wave.x,wave.y).length())
		var phase: float = at.x*wave.x+at.z*wave.y-clock*speed+wave.w
		var envelope := 0.9+0.22*cos((at.x*wave.x+at.z*wave.y)*0.23-clock*speed*0.115+wave.w)
		var macro_gain := 1.35 if wave.z>=0.3 else 1.0
		value += (sin(phase)-0.22*cos(phase*2.0))*wave.z*gain*envelope*macro_gain
	return value+surf_height(at,clock,wind)

## Local coastal break only; deep-water boat swell and red-water waves are unchanged.
static func surf_height(at: Vector3, clock: float, wind: float) -> float:
	var road := sin(at.z*0.031)*4.3+sin(at.z*0.078+0.6)*1.15
	var depth := LEVEL-ShoreGeometry.coast_height(at.x-road,at.z)
	var shoal := exp(-pow((depth-0.45)/1.20,2.0))
	var phase := (at.x-road)*0.53-clock*1.35+sin(at.z*0.11)*0.65
	var group := 0.72+0.28*sin(at.z*0.047-clock*0.19)
	return (sin(phase)+0.38*sin(2.0*phase))*shoal*group*(0.24+0.26*wind)

static func contains(at: Vector3) -> bool:
	# The excavation widens UNDER the surrounding ocean. Water occupies the
	# seaward volume, not every point below its surface in the ocean's XZ bounds.
	var shaft_radius := lerpf(60.0,112.0,smoothstep(0.0,90.0,-at.y))
	return at.x < -10.0 and at.x > -620.0 and absf(at.z-60.0)<620.0 and Vector2(at.x,at.z-196.0).length()>shaft_radius
