extends SceneTree
## Identical fixtures on baseline/candidate. Staged states are not natural motion proof.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var out:=OS.get_environment("R4B_GROUNDED_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	for i in 20: await process_frame
	var player=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	player.set_physics_process(false)
	var opening: Transform3D=eye.global_transform
	var opening_body: Transform3D=player.transform
	game._qa_daylight=0.26
	game._progression.set_process(false)
	game._progression.force_influence_for_qa(0.0)
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	var route=game.get_node("ShoreWorld/Abyss/DescentRoute").route_points
	var specs=[
		["opening",player.position,Vector3.ZERO,12.0],
		["road-squall",player.position,Vector3.ZERO,110.0],
		["coast-lull",Vector3(-20,0.4,28),Vector3(-90,4,65),12.0],
		["coast-squall",Vector3(-20,0.4,28),Vector3(-90,4,65),110.0],
		["junction",Vector3(game._world.road_center(22)-1.0,0.85,22),Vector3(-12,-1,32),110.0],
		["drainage",Vector3(-12.30245,-0.12,125.0),Vector3(-12.30245,-1.10,122.0),110.0],
		["metal",Vector3(game._world.road_center(116)-3.4,0.85,116),Vector3(game._world.road_center(118)-9,-0.9,118),110.0],
		["shelter-outside",route[82]+Vector3.UP*0.85,route[91]+Vector3.UP,110.0],
		["shelter-inside",route[100]+Vector3.UP*0.85,route[106]+Vector3.UP,110.0],
		["forest",trail.route[2]+Vector3.UP*0.85,trail.route[3]+Vector3.UP*2,110.0],
		["hill",trail.route[-2]+Vector3.UP*0.85,Vector3(-80,25,80),110.0],
		["rim",Vector3(game._world.road_center(139),0.85,139),Vector3(-30,-38,235),110.0]]
	var views=[]
	var contacts=[]
	for spec in specs:
		if spec[0] not in ["drainage","metal"]: continue
		if spec[0] in ["opening","road-squall"]:
			player.transform=opening_body;eye.global_transform=opening
		else: game._frame_target(spec[1],spec[2])
		player._camera_pitch=eye.rotation.x
		var weather=game._weather
		weather.set_process(false)
		weather.set_qa_weather_clock(spec[3])
		var profile: Dictionary=weather.weather_profile(spec[3])
		weather._current_rain=profile.rain;weather._current_wind=profile.wind
		weather._gust=weather.gust_envelope(spec[3]);weather._weather_state=profile.state
		weather._wetness=0.65;weather._film=0.35
		weather._fog_offset=Vector2(-0.82,0.24).normalized()*float(spec[3])*0.5
		weather._apply_weather()
		for i in 60:
			await physics_frame
			weather._exposure=weather._cover.eye_exposure
			weather._apply_weather()
		var observations=[]
		for sample in 30:
			await physics_frame
			var visible:=0;var live:=0;var footprint=0.0;var surfaces={}
			for k in 96:
				var data: Color=weather._impacts.multimesh.get_instance_custom_data(k)
				var age: float=weather._impact_clock-data.r-data.g
				if data.g<=0 or age<0 or age>0.42: continue
				var at: Vector3=weather._impacts.multimesh.get_instance_transform(k).origin
				live+=1
				var uv:=eye.unproject_position(at)
				if eye.is_position_behind(at) or not Rect2(Vector2.ZERO,Vector2(480,270)).has_point(uv): continue
				visible+=1
				footprint+=eye.unproject_position(at+Vector3.RIGHT*0.38).distance_to(uv)
				var key:=str(snappedf(data.b,0.01));surfaces[key]=int(surfaces.get(key,0))+1
			observations.append({"live":live,"onscreen":visible,"mean_quad_width_px":footprint/maxi(visible,1),"response_counts":surfaces})
		contacts.append({"view":spec[0],"samples":observations})
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+spec[0]+".png")
		var pool=game.get_node("WeatherDirector/RainAccumulation")
		print("POCKET_DIAG ",{"level":pool.level,"camera":eye.global_position,"projected_center":eye.unproject_position(Vector3(-12.30245,pool.level,122)),"material_sky_energy":pool.material.get_shader_parameter("wet_sky_energy"),"aabb":pool.get_node("SurveyedShinglePocket").get_aabb()})
		if spec[0]=="drainage":
			var diagnostic:=StandardMaterial3D.new();diagnostic.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;diagnostic.albedo_color=Color.WHITE;diagnostic.cull_mode=BaseMaterial3D.CULL_DISABLED
			pool.get_node("SurveyedShinglePocket").material_override=diagnostic
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(out+"/pocket-white-diagnostic.png")
			pool.get_node("SurveyedShinglePocket").material_override=pool.material
		views.append({"name":spec[0],"camera":str(eye.global_transform),"fov":eye.fov,"near":eye.near,"far":eye.far,"weather":weather.get_state()})
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"views":views,"contacts":contacts,"raster":str(root.content_scale_size),"engine":Engine.get_version_info(),"limits":"Identical camera/weather fixtures. Staged film/saturation. GPU particles, shader TIME and other world clocks are not pixel deterministic. Final natural progression evidence is separate."},"  "))
	await game._quit_cleanly(0)
