extends "res://tests/integration/collector_gallery_preview.gd"
func run() -> void:
	out=OS.get_environment("COLLECTOR_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);game._qa_daylight=0.12
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	player.position=abyss.route_point(0.34375)+Vector3.UP*0.85;player.velocity=Vector3.ZERO
	for i in 30:await physics_frame
	var start := player.position
	var index := 222;var direction := 1;var pause_tick := -1;var glanced := false
	var airborne := 0;var descent_end := Vector3.ZERO;var completed := false;var frame := 0
	for tick in 2400:
		var target: Vector3=abyss._route.route_points[index]
		var delta := target-player.position
		if Vector2(delta.x,delta.z).length()<0.65:
			if index==260 and direction==1:direction=-1;descent_end=player.position
			elif index==222 and direction==-1:completed=true;break
			index+=direction
		var yaw := atan2(-delta.x,-delta.z)
		if direction==1 and index==238 and not glanced:pause_tick=0;glanced=true
		if pause_tick>=0:
			Input.action_release("move_forward")
			var blend := smoothstep(0,60,pause_tick)*(1.0-smoothstep(120,180,pause_tick))
			player.rotation.y=yaw+deg_to_rad(35)*blend;player._camera_pitch=deg_to_rad(-22+4*blend)
			pause_tick+=1
			if pause_tick>=180:pause_tick=-1
		else:
			Input.action_press("move_forward");player.rotation.y=yaw;player._camera_pitch=deg_to_rad(-22 if direction==1 else -10)
		await physics_frame
		if not player.is_on_floor():airborne+=1
		if direction==1 and tick%4==0:await save("walk-%04d"%frame);frame+=1
	Input.action_release("move_forward")
	var result := {"source":OS.get_environment("SHORE_CAPTURE_COMMIT"),"engine":Engine.get_version_info(),"frames":records,"completed_down_and_back":completed,"airborne_ticks":airborne,"start":str(start),"descent_end":str(descent_end),"end":str(player.position),"return_distance_to_start":player.position.distance_to(start),"end_index":index,"glance_degrees":35,"glance_seconds":3,"fixed_fps":60,"video_fps":15,"staged_start_only":true}
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("REVEAL_ROUTE ",JSON.stringify({"completed":completed,"airborne":airborne,"return_error":player.position.distance_to(start),"frames":frame}))
	await game._quit_cleanly(0 if completed and airborne==0 else 2)
