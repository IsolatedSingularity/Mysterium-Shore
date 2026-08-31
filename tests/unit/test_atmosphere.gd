extends SceneTree

const MainScript := preload("res://src/core/main.gd")
const WeatherScript := preload("res://src/systems/weather_director.gd")


func _initialize() -> void:
	if WeatherScript.WEATHER_CYCLE_SECONDS > 20.0:
		_fail("weather cycle remains too slow")
		return
	var midnight := MainScript.daylight_for_phase(0.0)
	var noon := MainScript.daylight_for_phase(0.5)
	if midnight > 0.02 or noon < 0.98:
		_fail("day/night curve does not span a readable lighting range")
		return
	var gust_min := 1.0
	var gust_max := 0.0
	for step in 180:
		var gust := WeatherScript.gust_envelope(float(step) * 0.2)
		gust_min = minf(gust_min, gust)
		gust_max = maxf(gust_max, gust)
	if gust_min > 0.05 or gust_max < 0.90:
		_fail("wind system has no distinct calm and gust phases")
		return
	var calm := WeatherScript.weather_profile(1.0)
	var building := WeatherScript.weather_profile(5.0)
	var squall := WeatherScript.weather_profile(10.0)
	var clearing := WeatherScript.weather_profile(15.0)
	if calm["state"] != "CALM" or building["state"] != "BUILDING" or squall["state"] != "SQUALL" or clearing["state"] != "CLEARING":
		_fail("weather does not expose four distinct states inside 18 seconds")
		return
	if float(squall["rain"]) - float(calm["rain"]) < 0.80:
		_fail("alternate weather is not visually distinct")
		return
	print("ATMOSPHERE_PASS daylight_range=%.2f gust_range=%.2f weather=CALM>BUILDING>SQUALL>CLEARING" % [noon - midnight, gust_max - gust_min])
	quit(0)


func _fail(message: String) -> void:
	push_error("ATMOSPHERE_FAIL " + message)
	quit(2)
