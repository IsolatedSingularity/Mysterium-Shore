class_name ShoreExperience
extends RefCounted

## Authored values with units. Runtime owners are indexed in PROJECT_MAP.json.
## Geometry/wave equations remain in their domain owners, never duplicated here.
const RITUAL_SECONDS := 37.0
## Preserve the authored sequence at equivalent normalized ritual progress.
const RITUAL_TIME_SCALE := RITUAL_SECONDS/42.0
const FLOOD_START_SECONDS := 4.0*RITUAL_TIME_SCALE
const LIFT_START_SECONDS := 12.0*RITUAL_TIME_SCALE
const OVERWHELM_START_SECONDS := 31.0*RITUAL_TIME_SCALE
const FLOOD_END_SECONDS := 34.0*RITUAL_TIME_SCALE
const FLOOD_RISE_METRES := 24.0
const AFTERMATH_TOWERS := 12
const CROWN_STRETCH := 1.5
const RELIC_SCALE := 14.0
const HILL_WAYPOINTS := [Vector2(4.8,62),Vector2(17,99),Vector2(28,68),Vector2(41,106),Vector2(52,83),Vector2(58,108)]

static func on_hill_path(offset: float, z: float) -> bool:
	var p := Vector2(offset,z)
	if p.distance_to(Vector2(60,111))<8.0: return true
	for i in HILL_WAYPOINTS.size()-1:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p,HILL_WAYPOINTS[i],HILL_WAYPOINTS[i+1]))<2.5: return true
	return false
