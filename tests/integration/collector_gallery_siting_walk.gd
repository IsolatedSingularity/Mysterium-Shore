extends "res://tests/integration/collector_gallery_siting_oriented.gd"
# Same production controller and route before/after temporary diagnostic transform.
func run() -> void:
	out=OS.get_environment("COLLECTOR_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);game._qa_daylight=0.12
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	var preview := OS.get_environment("COLLECTOR_ORIENTED")=="1"
	if preview:
		var facing: MeshInstance3D=abyss.get_node("ExcavatedFacing")
		var st := SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p in facing.mesh.get_faces():
			var rel: Vector3=p-ShoreAbyss.CENTER;var a := atan2(rel.x,-rel.z);var d: float=-p.y
			var delta := cavity(a,d,1.1)-preload("res://src/world/collector_gallery.gd").recess(a,d)
			st.add_vertex(p+Vector3(sin(a),0,-cos(a))*delta)
		st.generate_normals();facing.mesh=st.commit()
		var gallery: Node3D=abyss.get_node("CollectorGallery")
		gallery.position=ShoreAbyss.CENTER+Vector3(sin(1.1)*86,-86,-cos(1.1)*86);gallery.rotation.y=-2.2954328825457715
	if "--fixed" in OS.get_cmdline_user_args():
		player.set_physics_process(false);game.get_node("ChasmProgression").set_process(false);game.get_node("ChasmProgression").force_influence_for_qa(1.0)
		var aim := ShoreAbyss.CENTER+Vector3(sin(3.2)*98,-71,-cos(3.2)*98)
		await shot("01-shaft-rim",abyss.route_point(0.015),aim)
		await shot("02-r3-landing",outer_lane(0.370),aim)
		await shot("03-lower-stair",abyss.route_point(0.77),aim+Vector3.UP*5)
		await shot("04-cross-shaft",abyss.route_point(0.585),aim)
		for t in [0.75,0.78,0.81,0.84]:
			await shot("approach-%.3f"%t,abyss.route_point(t),ShoreAbyss.CENTER+Vector3(sin(1.1)*86,-72,-cos(1.1)*86))
		FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"frames":records,"preview":preview,"production_unchanged":true},"  "))
		await game._quit_cleanly(0);return
	player.position=abyss.route_point(0.765)+Vector3.UP*0.85;player.velocity=Vector3.ZERO
	for i in 30:await physics_frame
	var start := player.position;var index := 493;var direction := 1;var pause_tick := -1;var glanced := false
	var airborne := 0;var completed := false;var frame := 0
	var controller_trace := []
	for tick in 2600:
		var target: Vector3=abyss._route.route_points[index];var delta := target-player.position
		if Vector2(delta.x,delta.z).length()<0.65:
			if index==526 and direction==1:direction=-1
			elif index==493 and direction==-1:completed=true;break
			index+=direction
		var yaw := atan2(-delta.x,-delta.z)
		if direction==1 and index==515 and not glanced:pause_tick=0;glanced=true
		if pause_tick>=0:
			Input.action_release("move_forward")
			var blend := smoothstep(0,60,pause_tick)*(1.0-smoothstep(120,180,pause_tick))
			player.rotation.y=yaw+deg_to_rad(-20)*blend;player._camera_pitch=deg_to_rad(-10+28*blend)
			pause_tick+=1
			if pause_tick>=180:pause_tick=-1
		else:
			Input.action_press("move_forward");player.rotation.y=yaw;player._camera_pitch=deg_to_rad(-10)
		await physics_frame
		if not player.is_on_floor():airborne+=1
		controller_trace.append({"tick":tick,"index":index,"position":vec(player.position),"floor":player.is_on_floor()})
		if direction==1 and tick%4==0:await save("walk-%04d"%frame);frame+=1
	Input.action_release("move_forward")
	var result := {"preview":preview,"production_unchanged":true,"collision_unchanged":true,"frames":records,"trace":controller_trace,"completed_down_and_back":completed,"airborne_ticks":airborne,"start":vec(start),"end":vec(player.position),"return_distance":player.position.distance_to(start),"end_index":index,"glance_yaw":-20,"glance_pitch_from_to":[-10,18],"glance_seconds":3,"fixed_fps":60,"video_fps":15,"staged_start_only":true}
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("SITING_ROUTE ",JSON.stringify({"completed":completed,"airborne":airborne,"return_distance":player.position.distance_to(start),"frames":frame}))
	await game._quit_cleanly(0 if completed and airborne==0 else 2)
