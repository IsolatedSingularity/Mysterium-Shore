extends SceneTree
const LighthouseScript := preload("res://src/world/lighthouse_system.gd")
func _initialize() -> void:
	var lighthouse := LighthouseScript.new()
	var watcher := Vector3(0,0.82,139)
	var previous := Vector3.ZERO
	for i in 201:
		lighthouse.update_abyss_watch(lerpf(0.62,1.0,float(i)/200.0),watcher)
		var crown: Vector3 = lighthouse._curve_point(0.90)
		var roof: Vector3 = lighthouse._curve_point(0.938)
		# Compare in the original 130 km model's units. Vector3 positions are
		# float32; scaling the entire model also scales its absolute roundoff.
		var measured_length := roof.distance_to(crown)*130000.0/LighthouseScript.TOWER_HEIGHT
		if absf(measured_length-(0.938-0.90)*130000.0*ShoreExperience.CROWN_STRETCH)>0.02:
			push_error("HORROR_DIRECTION_FAIL rigid lantern changed proportions")
			quit(2)
			return
		if i > 0 and crown.distance_to(previous) > LighthouseScript.TOWER_HEIGHT*0.014:
			push_error("HORROR_DIRECTION_FAIL discontinuous bow")
			quit(2)
			return
		previous = crown
	if absf(lighthouse.get_watch_angle_degrees()-150.0)>0.2:
		push_error("HORROR_DIRECTION_FAIL beacon chamber must bow downward")
		quit(2)
		return
	if LighthouseScript.RADIUS_SCALE < 22.8 or LighthouseScript.TOWER_HEIGHT < 260000:
		push_error("HORROR_DIRECTION_FAIL requested enlargement missing")
		quit(2)
		return
	if previous.distance_to(watcher)<30000.0 or previous.y<30000.0:
		push_error("HORROR_DIRECTION_FAIL distant crown lost its breathing room")
		quit(2)
		return
	# Approved revision doubles distance at fixed tower dimensions. Preserve a
	# substantial angular silhouette without the former overhead-only contract.
	if absf(Vector2(LighthouseScript.ISLAND_POSITION.x,LighthouseScript.ISLAND_POSITION.z).length()-262933.45)>2.0:
		push_error("HORROR_DIRECTION_FAIL requested offshore distance missing")
		quit(2)
		return
	if 2.0*atan(730.0*LighthouseScript.RADIUS_SCALE/previous.distance_to(watcher)) < deg_to_rad(15):
		push_error("HORROR_DIRECTION_FAIL apparent lantern scale too small")
		quit(2)
		return
	# A rigid crown descends into view throughout the finale without changing size.
	var deep_eye := Vector3(64,-100,245)
	for i in 101:
		lighthouse.finale_pressure=float(i)/100.0
		lighthouse.update_abyss_watch(1.0,deep_eye)
		var crown: Vector3=lighthouse._curve_point(0.90)
		var roof: Vector3=lighthouse._curve_point(0.938)
		if absf(crown.distance_to(roof)/LighthouseScript.TOWER_HEIGHT-0.038*ShoreExperience.CROWN_STRETCH)>0.00000016:
			push_error("HORROR_DIRECTION_FAIL finale deforms crown")
			quit(2)
			return
	var rendered := deep_eye+(lighthouse._curve_point(LighthouseScript.CROWN_T)-deep_eye)*LighthouseScript.LANDMARK_RENDER_SCALE
	if Vector2(rendered.x,rendered.z-196).length()>0.02 or rendered.y>400.0:
		push_error("HORROR_DIRECTION_FAIL finale crown misses shaft opening")
		quit(2)
		return
	lighthouse.finale_pressure=0.0
	lighthouse.build()
	var bounds: AABB = (lighthouse.get_node("ColossalLighthouseTower/LowerMasonry") as MeshInstance3D).custom_aabb
	for watch in [0.0,0.72,0.9,1.0]:
		for eye in [watcher,Vector3(-100,0,40),Vector3(90,1,130)]:
			lighthouse.update_abyss_watch(float(watch),eye)
			for i in 96:
				var t := float(i)/100.0
				var point: Vector3 = lighthouse._curve_point(t)
				for axis in [Vector3.RIGHT,Vector3.LEFT,Vector3.UP,Vector3.DOWN,Vector3.FORWARD,Vector3.BACK]:
					if not bounds.has_point(point+axis*1600.0*LighthouseScript.RADIUS_SCALE):
						push_error("HORROR_DIRECTION_FAIL displaced geometry outside culling bounds")
						quit(2)
						return
	lighthouse.free()
	print("HORROR_DIRECTION_PASS crown=rigid distance=over30km bend=150deg curve=continuous samples=201 apparent_width=over15deg")
	quit(0)
