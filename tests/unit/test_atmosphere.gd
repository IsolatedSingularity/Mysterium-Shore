extends SceneTree
const MainScript := preload("res://src/core/main.gd")
const WeatherScript := preload("res://src/systems/weather_director.gd")
func _initialize() -> void:
	if MainScript.opening_daylight(0.0) < 0.8 or MainScript.opening_daylight(10.0) > 0.25:
		push_error("ATMOSPHERE_FAIL opening must darken within ten seconds")
		quit(2)
		return
	for second in range(10,300):
		var light := MainScript.opening_daylight(float(second))
		if light < 0.09 or light > 0.23:
			push_error("ATMOSPHERE_FAIL night lost readable pulse range")
			quit(2)
			return
	var weather := WeatherScript.new()
	if float(weather.get_state().rain_intensity) < 0.65:
		push_error("ATMOSPHERE_FAIL rain missing at launch")
		quit(2)
		return
	weather.free()
	print("ATMOSPHERE_PASS opening=9s rain=immediate night=bounded")
	quit(0)
