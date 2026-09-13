class_name ShoreSeaState
extends RefCounted

## The same four wave components are supplied to the water shader. Boat, swimmer
## and rain sample this clock/height, rather than running separate bob animations.
const LEVEL := -3.72
const WAVES := [Vector4(0.145,0.047,0.32,0.0), Vector4(0.064,-0.113,0.18,1.7), Vector4(-0.211,0.079,0.08,3.1), Vector4(0.337,0.153,0.035,0.8)]

static func height(at: Vector3, clock: float, wind: float) -> float:
	var road := sin(at.z*0.031)*4.3+sin(at.z*0.078+0.6)*1.15
	var beach := smoothstep(-40.0,-12.0,at.x-road)
	var gain := (0.65+wind*0.65)*(1.0-beach*0.58)
	var value := LEVEL
	for wave in WAVES:
		var speed := sqrt(9.81*Vector2(wave.x,wave.y).length())
		value += sin(at.x*wave.x+at.z*wave.y-clock*speed+wave.w)*wave.z*gain
	return value

static func contains(at: Vector3) -> bool:
	# Match the rendered sea and its dry shaft exclusion; altitude is irrelevant.
	return at.x < -10.0 and at.x > -620.0 and absf(at.z-60.0)<620.0 and Vector2(at.x,at.z-196.0).length()>60.0
