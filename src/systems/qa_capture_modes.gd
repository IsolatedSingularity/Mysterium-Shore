extends RefCounted

const ProgressionScript := preload("res://src/systems/chasm_progression.gd")


static func configure(game: Node3D) -> void:
	var args: Array[String] = game._arguments
	var world: Node3D = game._world
	var player: Node3D = game._player
	var weather: ShoreWeatherDirector = game._weather
	if "--review-hydra" in args or "--verify-hydra" in args:
		preload("res://src/systems/hydra_playtest.gd").start(game, "--verify-hydra" in args)
	var forced_influence := -1.0
	var reframe_watching_lighthouse := false
	if "--review-drowned-chamber" in args:
		var basin := world.get_node("Abyss/DescentRoute/RedTidalBasin")
		player.position = basin.approach[0] + Vector3.UP * 0.84
		var offset: Vector3 = basin.approach[-1] + Vector3.UP * 15 - player.get_node("FirstPersonCamera").global_position
		player.rotation.y = atan2(-offset.x, -offset.z)
		player._camera_pitch = atan2(offset.y, Vector2(offset.x, offset.z).length())
	if "--performance-test" in args:
		game._performance_enabled = true
		game._performance_warmup = game.PERFORMANCE_WARMUP_FRAMES
	if "--performance-no-shadows" in args:
		game._moonlight.shadow_enabled = false
	if "--performance-baseline" in args:
		world.visible = false
		weather.visible = false
		game.get_node("PostProcessLayer").visible = false
	if "--capture-rain-low" in args:
		weather.set_qa_rain_override(0.14)
	elif "--capture-rain-gust" in args:
		weather.set_qa_rain_override(0.92)
	if "--capture-weather-calm" in args:
		weather.set_qa_weather_clock(1.0)
	elif "--capture-weather-squall" in args:
		weather.set_qa_weather_clock(10.0)
	if "--capture-day" in args:
		game._qa_daylight = 0.85
	elif "--capture-night" in args:
		game._qa_daylight = 0.12
	if "--capture-abyss" in args or "--capture-abyss-lip" in args:
		game._frame_target(Vector3(world.road_center(141.0), 0.82, 141.0), Vector3(world.road_center(211.0), -58.0, 250.0))
		forced_influence = 1.0
	elif "--capture-descent" in args:
		var abyss := world.get_node("Abyss") as ShoreAbyss
		game._frame_target(abyss.route_point(0.65) + Vector3.UP * 0.85, abyss.route_point(0.70) + Vector3.UP)
		forced_influence = 1.0
	elif "--capture-abyss-far" in args:
		game._frame_target(Vector3(world.road_center(76.0), 1.08, 76.0), Vector3(world.road_center(150.0), -5.0, 150.0))
		forced_influence = ProgressionScript.influence_for_z(76.0)
	elif "--capture-abyss-mid" in args:
		game._frame_target(Vector3(world.road_center(111.0), 1.08, 111.0), Vector3(world.road_center(165.0), -18.0, 165.0))
		forced_influence = ProgressionScript.influence_for_z(111.0)
	elif "--capture-lighthouse-watch" in args:
		game._frame_target(Vector3(world.road_center(139.0), 0.82, 139.0), world.get_lighthouse_target())
		forced_influence = 1.0
		reframe_watching_lighthouse = true
	elif "--capture-trees-watch" in args:
		var witness := world.get_node("Props/ForestWitness") as Node3D
		var eye := witness.position + Vector3(-12, 0, -12)
		eye.y = ShoreGeometry.coast_height(eye.x - world.road_center(eye.z), eye.z) + 0.85
		game._frame_target(eye, witness.position + Vector3.UP * 7)
		forced_influence = 1.0
	elif "--capture-finale" in args:
		game.get_node("ShoreRitual").set_physics_process(false)
		world.get_node("LighthouseLandmark").finale_pressure = 1.0
		ShoreRedSeaState.rise = ShoreExperience.FLOOD_RISE_METRES
		ShoreRedSeaState.agitation = 1.0
		game._frame_target(Vector3(60, -98, 245), Vector3(0, 50, 196))
		forced_influence = 1.0
	elif "--capture-aftermath" in args:
		world.get_node("LighthouseLandmark").persistent_red = true
		world.get_node("LighthouseLandmark")._aftermath.age = 30.0
		game._frame_target(Vector3(0, 1, 40), Vector3(-1000, 450, 400))
	elif "--capture-lighthouse" in args:
		game._frame_target(Vector3(world.road_center(-10.0) - 1.2, 1.08, -10.0), world.get_lighthouse_target())
	elif "--capture-beach" in args:
		game._frame_target(Vector3(world.road_center(18.0) - 0.8, 2.7, 18.0), Vector3(world.road_center(28.0) - 25.0, -3.2, 28.0))
	elif "--capture-switchback" in args:
		game._frame_target(Vector3(13.58, 3.453634, 84), Vector3(19.11672, 5.181457, 94))
	elif "--capture-switchback-turn" in args:
		game._frame_target(Vector3(17.41672, 5.331457, 94), Vector3(23.58, 13.01282, 84))
	elif "--capture-buoy" in args:
		game._frame_target(Vector3(-25, -0.6, -48), Vector3(-78, 3, -60))
	elif "--capture-coast-buoy" in args:
		game._frame_target(Vector3(world.road_center(-28), 0.85, -28), Vector3(-78, 4, -60))
	elif "--capture-boat" in args:
		game._frame_target(Vector3(-69, -2.7, 48), Vector3(-74, -2.6, 54))
	elif "--capture-red-sea" in args:
		game._frame_target(Vector3(0, ShoreRedSeaState.LEVEL - 0.1, 196), Vector3(0, ShoreRedSeaState.LEVEL, 250))
	elif "--capture-sump" in args:
		game._frame_target(Vector3(8, -111, 188), Vector3(6, -114, 199))
	elif "--capture-moon" in args:
		game._frame_target(Vector3(-18.0, -1.7, 28.0), Vector3(-9000, 1400, -3500))
	elif "--capture-car-sedan" in args:
		game._frame_target(Vector3(world.road_center(-23.0) - 1.2, 1.08, -23.0), Vector3(world.road_center(-14.0) - 2.75, 0.9, -14.0))
	elif "--capture-car-wagon" in args:
		game._frame_target(Vector3(world.road_center(47.0) + 0.8, 1.08, 47.0), Vector3(world.road_center(58.0) + 2.15, 0.9, 58.0))
	elif "--capture-car-burned" in args:
		game._frame_target(Vector3(world.road_center(13.0) - 0.8, 1.08, 13.0), Vector3(world.road_center(24.0) - 2.9, 0.9, 24.0))
	if forced_influence >= 0.0:
		game._progression.force_influence_for_qa(forced_influence)
	if reframe_watching_lighthouse:
		game._frame_target(Vector3(world.road_center(139.0), 0.82, 139.0), world.get_lighthouse_target())
