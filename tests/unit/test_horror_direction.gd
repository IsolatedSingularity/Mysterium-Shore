extends SceneTree

const LighthouseScript := preload("res://src/world/lighthouse_system.gd")
const AmbienceScript := preload("res://src/audio/ambience_director.gd")


func _initialize() -> void:
	if not is_equal_approx(absf(LighthouseScript.ISLAND_POSITION.x), 520000.0):
		_fail("lighthouse is not at the colossal skyline distance")
		return
	if not is_equal_approx(LighthouseScript.TOWER_HEIGHT, 470880.0):
		_fail("lighthouse is not at the colossal skyline height")
		return
	if LighthouseScript.RADIUS_SCALE < 300.0:
		_fail("lighthouse base is still too thin for its colossal height")
		return
	if LighthouseScript.TOWER_HEIGHT / LighthouseScript.ISLAND_POSITION.length() < 0.75:
		_fail("lighthouse skyline silhouette is not visually dominant")
		return
	var lighthouse := LighthouseScript.new()
	lighthouse.update_abyss_watch(1.0, Vector3.ZERO)
	if absf(lighthouse.get_watch_angle_degrees() - 90.0) > 0.01:
		_fail("lighthouse watch bend is not 90 degrees")
		return
	lighthouse.update_abyss_watch(LighthouseScript.WATCH_START_INFLUENCE, Vector3.ZERO)
	if lighthouse.get_watch_angle_degrees() > 0.01:
		_fail("watch bend begins before the final approach")
		return
	var previous_db := AmbienceScript.drone_mix_db(0.0, 0.0, 0.0, 0.0)
	for influence in [0.2, 0.4, 0.6, 0.8, 1.0]:
		var current_db := AmbienceScript.drone_mix_db(float(influence), 0.0, 0.0, float(influence) * 0.30)
		if current_db <= previous_db:
			_fail("OST escalation is not strictly increasing")
			return
		previous_db = current_db
	var period := AmbienceScript.breath_period(1.0)
	var pressure := 0.0
	var last_pressure := pressure
	for _second in 45:
		pressure = AmbienceScript.accumulate_pressure(pressure, 1.0, 1.0)
		if pressure < last_pressure:
			_fail("OST pressure can fall while approaching")
			return
		last_pressure = pressure
	var quiet_floor := AmbienceScript.drone_mix_db(1.0, 0.0, 0.0, 0.0)
	var built_floor := AmbienceScript.drone_mix_db(1.0, 0.0, 0.0, pressure)
	var built_peak := AmbienceScript.drone_mix_db(1.0, 0.0, period * 0.68, pressure)
	var second_peak := AmbienceScript.drone_mix_db(1.0, 0.0, period + period * 0.68, pressure)
	var second_trough := AmbienceScript.drone_mix_db(1.0, 0.0, period + period * 0.98, pressure)
	if built_floor - quiet_floor < 11.0 or built_peak - built_floor < 4.5 or second_peak - second_trough < 4.5 or built_peak > -2.3:
		_fail("OST does not continuously build beneath its breathing surge")
		return
	print("HORROR_DIRECTION_PASS distance=520000m height=470880m bend=90deg cumulative=%.1fdB breath=%.1fdB cycles=2" % [built_floor - quiet_floor, built_peak - built_floor])
	lighthouse.free()
	quit(0)


func _fail(message: String) -> void:
	push_error("HORROR_DIRECTION_FAIL " + message)
	quit(2)
