extends SceneTree
const LighthouseScript := preload("res://src/world/lighthouse_system.gd")
func _initialize() -> void:
	var lighthouse := LighthouseScript.new()
	var watcher := Vector3(0,0.82,139)
	var previous := Vector3.ZERO
	for i in 101:
		lighthouse.update_abyss_watch(lerpf(0.62,1.0,float(i)/100.0),watcher)
		var crown: Vector3 = lighthouse._curve_point(0.90)
		var roof: Vector3 = lighthouse._curve_point(0.938)
		if absf(roof.distance_to(crown)-(0.938-0.90)*LighthouseScript.TOWER_HEIGHT)>0.02:
			push_error("HORROR_DIRECTION_FAIL rigid lantern changed proportions")
			quit(2)
			return
		if i > 0 and crown.distance_to(previous) > LighthouseScript.TOWER_HEIGHT*0.014:
			push_error("HORROR_DIRECTION_FAIL discontinuous bow")
			quit(2)
			return
		previous = crown
	if absf(lighthouse.get_watch_angle_degrees()-102.0)>0.2:
		push_error("HORROR_DIRECTION_FAIL beacon chamber must bow downward")
		quit(2)
		return
	if LighthouseScript.RADIUS_SCALE < 1.9 or LighthouseScript.TOWER_HEIGHT < 27000:
		push_error("HORROR_DIRECTION_FAIL requested enlargement missing")
		quit(2)
		return
	if previous.distance_to(watcher)<35000.0 or previous.y<30000.0:
		push_error("HORROR_DIRECTION_FAIL distant crown lost its breathing room")
		quit(2)
		return
	lighthouse.free()
	print("HORROR_DIRECTION_PASS crown=rigid distance=over35km bend=102deg curve=continuous samples=101")
	quit(0)
