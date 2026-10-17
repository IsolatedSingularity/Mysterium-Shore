class_name ShoreExperience
extends RefCounted

## Authored values with units. Runtime owners are indexed in PROJECT_MAP.json.
## Geometry/wave equations remain in their domain owners, never duplicated here.
const RITUAL_SECONDS := 18.5
## Normalized shake/light modulation; flood and audio now have explicit beat timing.
const RITUAL_TIME_SCALE := RITUAL_SECONDS/42.0
const FLOOD_START_SECONDS := 1.25
const LIFT_START_SECONDS := 4.0
const OVERWHELM_START_SECONDS := 16.0
const FLOOD_END_SECONDS := 17.0
const FLOOD_RISE_METRES := 24.0
# Water retains the accepted early response; crown contact resolves its short tail.
const WATER_RISE_START_SECONDS := 1.25
const WATER_RISE_END_SECONDS := 14.0
const WATER_CARRIER_RESPONSE_SECONDS := 0.9
const AFTERMATH_TOWERS := 8
const CROWN_STRETCH := 1.5
const RELIC_SCALE := 14.0
const HILL_WAYPOINTS := [Vector2(4.8,62),Vector2(5.5,73),Vector2(5.5,84),Vector2(10.5,84),Vector2(15.3,92),Vector2(15.3,94),Vector2(18.7,94),Vector2(18.7,92),Vector2(20.5,84),Vector2(20.5,72),Vector2(27,94),Vector2(32,108),Vector2(38,98),Vector2(45,106),Vector2(51,99),Vector2(58,108)]

static func flood_fraction(age: float) -> float:
	return smoothstep(WATER_RISE_START_SECONDS,WATER_RISE_END_SECONDS,age)

static func flood_velocity(age: float) -> float:
	var span := WATER_RISE_END_SECONDS-WATER_RISE_START_SECONDS
	var t := clampf((age-WATER_RISE_START_SECONDS)/span,0.0,1.0)
	return FLOOD_RISE_METRES*6.0*t*(1.0-t)/span

static func chasm_depth_at(eye: Vector3) -> float:
	# Presentation mask only, not a water/terrain geometry authority. Existing
	# chamber extent and nominal sediment bed give a spatial, traversal-free map.
	var mask := 1.0-smoothstep(98.0,108.0,Vector2(eye.x,eye.z).distance_to(ShoreRedSeaState.CENTER))
	var bed_y := ShoreRedSeaState.LEVEL-ShoreBasinFloor.BED_DEPTH
	return mask*smoothstep(0.0,-bed_y,-eye.y)

static func on_hill_path(offset: float, z: float) -> bool:
	var p := Vector2(offset,z)
	if p.distance_to(Vector2(60,111))<8.0: return true
	for i in HILL_WAYPOINTS.size()-1:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,HILL_WAYPOINTS[i],HILL_WAYPOINTS[i+1]))<2.5: return true
	return false
