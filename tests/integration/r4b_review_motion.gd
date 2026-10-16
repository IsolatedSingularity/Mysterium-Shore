extends SceneTree
## Native movie/audio evidence, never a frame-pacing measurement.
## Scene clocks are explicitly relocated between chapters, then run at 1x.
var game: Node
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var out := OS.get_environment("R4B_MEDIA_OUT")
	if out.is_empty(): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	if not game.has_node("ShoreWorld/Abyss/OldBIntegrated"):
		push_error("Review evidence must use the configured integrated scene")
		await game._quit_cleanly(2);return
	var p=game.get_node("Player")
	var eye: Camera3D=p.get_node("FirstPersonCamera")
	var weather=game._weather
	game._qa_daylight=0.26
	game._progression.set_process(false)
	game._progression.force_influence_for_qa(0.0)
	p._automated_input=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	root.grab_focus()
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var route=game.get_node("ShoreWorld/Abyss/DescentRoute").route_points
	var mid: int=route.size()/2
	var specs=[
		["coast-squall",Vector3(-20,0.4,28),Vector3(-90,4,65),110.0,16.0,false],
		["coast-lull",Vector3(-20,0.4,28),Vector3(-90,4,65),5.0,8.0,false],
		["material-contact",Vector3(game._world.road_center(18)-0.8,2.7,18),Vector3(game._world.road_center(28)-25,-3.2,28),110.0,6.0,false],
		["forest-walk",trail.route[2]+Vector3.UP*0.85,trail.route[3]+Vector3.UP*1.5,110.0,8.0,true],
		["hill",trail.route[-2]+Vector3.UP*0.85,Vector3(-80,25,80),110.0,6.0,false],
		["rim",Vector3(game._world.road_center(139),0.85,139),game._world.get_lighthouse_target(),110.0,8.0,false],
		["gallery-walk",route[mid]+Vector3.UP*0.85,route[mid+3]+Vector3.UP,110.0,8.0,true],
		["red-water",Vector3(60,-112.2,245),Vector3(62,-114.6,250),110.0,5.0,false],
		["shore-swim",Vector3(-20,-2,28),Vector3(-70,-3,28),110.0,7.0,true]
	]
	var records=[]
	var movie_start:=Engine.get_process_frames()
	for spec in specs:
		p.set_physics_process(false)
		game._frame_target(spec[1],spec[2]);p._camera_pitch=eye.rotation.x
		p.velocity=Vector3.ZERO;p.reset_physics_interpolation()
		weather.set_qa_weather_clock(spec[3])
		weather._fog_offset=Vector2.ZERO
		weather._wetness=0.8;weather._film=0.6
		p.set_physics_process(spec[5])
		var start:=Engine.get_process_frames()
		print("R4B_MEDIA_CHAPTER ",spec[0]," frame=",start)
		var record={"chapter":spec[0],"start_frame":start,"requested_position":str(spec[1]),"requested_target":str(spec[2]),"fov":eye.fov,"ordinary_input":spec[5],"states":[]}
		for frame in int(spec[4]*30):
			if spec[5]:
				Input.action_press("move_forward")
				var mouse:=InputEventMouseMotion.new()
				mouse.relative=Vector2(sin(float(frame)/30.0)*0.55,cos(float(frame)/45.0)*0.12)
				Input.parse_input_event(mouse)
				if spec[0]=="shore-swim" and frame>90: Input.action_press("swim")
			await RenderingServer.frame_post_draw
			if frame%30==0:
				var row=weather.get_state()
				row["position"]=str(p.position)
				row["camera"]=str(eye.global_transform)
				row["water_depth"]=p.camera_water_depth
				row["master_peak_db"]=AudioServer.get_bus_peak_volume_left_db(0,0)
				row["rain_gain_db"]=AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Rain"))
				row["wind_gain_db"]=AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Wind"))
				row["rain_source_db"]=game._ambience._rain.volume_db
				row["wind_source_db"]=game._ambience._wind.volume_db
				record.states.append(row)
			if frame==int(spec[4]*30)-1:
				root.get_texture().get_image().save_png(out+"/"+spec[0]+".png")
		Input.action_release("move_forward");Input.action_release("swim")
		records.append(record)
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"engine":Engine.get_version_info(),"movie_first_chapter_frame":movie_start,"fixed_fps":30,"raster":str(root.content_scale_size),"args":OS.get_cmdline_user_args(),"chapters":records,"limits":"Fixed-fps renderer/movie mix. Chapter relocations and weather-clock samples are explicit. Movement chapters use production Input/controller. No frame-time, real-time playback or subjective listening claim."},"  "))
	print("R4B_MEDIA_COMPLETE")
	await game._quit_cleanly(0)
