extends SceneTree
## Observe real exposed contacts and suppression with the production physics world.
var failures: Array[String]=[]
var rows=[]
func _initialize() -> void: run.call_deferred()
func check(ok: bool,message: String) -> void:
	if not ok: failures.append(message);push_error(message)
func run() -> void:
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var player=game.get_node("Player")
	var weather=game.get_node("WeatherDirector")
	player.set_physics_process(false)
	weather.set_process(false)
	weather._current_rain=0.9;weather._current_wind=0.6
	weather._apply_weather()
	var visible_road:=0
	var max_contact_error:=0.0
	var worst_contact: Dictionary={}
	var shelter_errors:=0
	for location in ["road","gallery","underwater"]:
		if location=="road":
			player.position=Vector3(game._world.road_center(-31)-0.8,0.85,-31)
			player.rotation.y=PI
		elif location=="gallery":
			var route=game.get_node("ShoreWorld/Abyss/DescentRoute").route_points
			player.position=route[route.size()/2]+Vector3.UP*0.85
		else: player.position=Vector3(-30,-7,28)
		player.reset_physics_interpolation()
		player.update_camera_water_state()
		for i in 90: await physics_frame
		var live:=0
		for i in 60:
			await physics_frame
			for k in 96:
				var data: Color=weather._impacts.multimesh.get_instance_custom_data(k)
				var age: float=weather._impact_clock-data.r-data.g
				if data.g<=0.0 or age<0.0 or age>0.48: continue
				live+=1
				var at: Vector3=weather._impacts.multimesh.get_instance_transform(k).origin
				var normal: Vector3=weather._impacts.multimesh.get_instance_transform(k).basis.y
				var space=player.get_world_3d().direct_space_state
				var q:=PhysicsRayQueryParameters3D.create(at+normal*0.1,at-normal*0.15)
				q.exclude=[player.get_rid()]
				var hit: Dictionary=space.intersect_ray(q)
				if location=="road" and not hit.is_empty():
					var error:=absf(at.distance_to(hit.position)-0.018)
					if error>max_contact_error:
						max_contact_error=error
						worst_contact={"at":str(at),"normal":str(normal),"retraced":str(hit.position),"collider":str(hit.collider.get_path()),"surface":String(hit.collider.get_meta("footstep_surface","")),"data":str(data)}
					if String(hit.collider.get_meta("footstep_surface",""))=="asphalt": visible_road+=1
				q.from=at+normal*0.06;q.to=at-weather._rain_process_material.direction*120.0
				if not space.intersect_ray(q).is_empty(): shelter_errors+=1
		rows.append({"location":location,"live_sample_count":live,"eye_exposure":weather._cover.eye_exposure,"camera_water_depth":player.camera_water_depth})
		if location=="underwater": check(live==0,"submerged camera has no live rain impacts after expiry")
	check(visible_road>0,"exposed asphalt receives real rain contacts")
	check(max_contact_error<0.004,"solid contacts remain within 4 mm of their intended 18 mm visual offset")
	check(shelter_errors==0,"live contacts have unobstructed upstream rain paths")
	var pools=game.get_node("WeatherDirector/RainAccumulation")
	check(pools.contains_surface(Vector3(-12.30245,-1.2,122)),"surveyed standing water takes priority over its bed")
	check(not pools.contains_surface(Vector3(-10,-0.3,122)),"puddle classification remains bounded")
	var arrays: Array=pools.get_node("SurveyedShinglePocket").mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var facing_failures:=0
	for i in range(0,vertices.size(),3):
		if (vertices[i+1]-vertices[i]).cross(vertices[i+2]-vertices[i]).y>=0.0: facing_failures+=1
	check(facing_failures==0,"free-water triangles face upward in Godot's clockwise winding")
	FileAccess.open(OS.get_environment("R4B_GROUNDED_CONTACT_OUT"),FileAccess.WRITE).store_string(JSON.stringify({"failures":failures,"observations":rows,"asphalt_sample_contacts":visible_road,"max_contact_error_m":max_contact_error,"worst_contact":worst_contact,"blocked_contacts":shelter_errors,"water_triangles":vertices.size()/3},"  "))
	print("R4B_GROUNDED_CONTACT_","PASS" if failures.is_empty() else "FAIL",failures)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
