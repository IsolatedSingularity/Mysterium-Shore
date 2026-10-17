extends SceneTree
## Diagnostic windows around retained continuous-route spikes. Relocation occurs
## ONLY before each window; movement within it uses the real controller/physics.
var game: Node
var player: Node3D
var rows := []
var windows := []
var failures := []
var section := ""
var visit := 0
var previous := 0
var pre_draw := 0
var observer_usec := 0
var physics_ticks := 0
var start_ticks := 0
var out := ""
func _initialize() -> void: run.call_deferred()
func begin_draw() -> void: pre_draw=Time.get_ticks_usec()
func count_physics() -> void: physics_ticks+=1
func sample() -> void:
	var now:=Time.get_ticks_usec()
	if previous>0:
		rows.append([visit,section,(now-previous)/1000.0,(now-pre_draw)/1000.0,Performance.get_monitor(Performance.TIME_PROCESS)*1000,Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,RenderingServer.viewport_get_measured_render_time_cpu(root.get_viewport_rid()),RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid()),Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),player.position.x,player.position.y,player.position.z,physics_ticks-start_ticks,observer_usec/1000.0])
	previous=now;start_ticks=physics_ticks;observer_usec=Time.get_ticks_usec()-now
func nearest(route: PackedVector3Array, at: Vector3) -> int:
	var best:=0
	for i in route.size():
		if route[i].distance_squared_to(at)<route[best].distance_squared_to(at):best=i
	return best
func walk(at: Vector3) -> void:
	Input.action_press("move_forward")
	for tick in 600:
		var d:=Vector2(at.x-player.position.x,at.z-player.position.z)
		if d.length()<0.24: return
		player.rotation.y=atan2(-d.x,-d.y)
		await physics_frame
		if game._is_respawning:break
	failures.append({"target":str(at),"position":str(player.position),"section":section})
func run() -> void:
	out=OS.get_environment("R4B_TARGET_OUT")
	seed(711);Engine.max_fps=0
	var construction_start:=Time.get_ticks_usec()
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	var construction_ms:=(Time.get_ticks_usec()-construction_start)/1000.0
	while game.get("atmosphere_ready")==false:await process_frame
	# The installed-equivalent scene also has a deferred integrated-gallery
	# builder. Let it complete at normal spawn, outside all interactive windows.
	for i in 20:await process_frame
	var ready_ms:=(Time.get_ticks_usec()-construction_start)/1000.0
	player=game.get_node("Player")
	player._automated_input=true
	var diagnostic:=OS.get_environment("R4B_TARGET_DIAG")
	if diagnostic=="beacon-off":game.find_child("BeaconSurfaceLight",true,false).hide()
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(),true)
	physics_frame.connect(count_physics)
	var gallery=game.get_node("ShoreWorld/Abyss/DescentRoute")
	var route: PackedVector3Array=gallery.route_points
	var approach: PackedVector3Array=gallery.get_node("RedTidalBasin").approach
	var low:=nearest(route,Vector3(76.9,-109.05,230.35))
	var upper_start:=nearest(route,Vector3(57.6,-24.01,212.2))
	var upper_end:=nearest(route,Vector3(56.6,-18.61,187.4))
	var sections=[{"name":"lower-entry","points":route.slice(maxi(0,low-4),route.size()),"clock":274.0}, {"name":"gallery-bottom","points":PackedVector3Array([route[-1],approach[0],approach[1],approach[2]]),"clock":280.0}]
	var upper:=PackedVector3Array()
	for i in range(mini(route.size()-1,upper_start+4),maxi(0,upper_end-4)-1,-1):upper.append(route[i])
	sections.append({"name":"dry-return","points":upper,"clock":431.0})
	var info={"engine":Engine.get_version_info(),"adapter":RenderingServer.get_video_adapter_name(),"raster":str(root.content_scale_size),"window":str(root.size),"fov":player.get_node("FirstPersonCamera").fov,"cap":Engine.max_fps,"vsync":DisplayServer.window_get_vsync_mode(),"construction_ms":construction_ms,"ready_ms":ready_ms,"startup":game.get("atmosphere_startup_report"),"method":"Three windows from historical spike coordinates; explicit relocation before window; ordinary input, live physics; no encoding or cache purge; shared elapsed clock landmarks, not full-route state equivalence."}
	info["diagnostic"]=diagnostic
	var visits:=maxi(1,int(OS.get_environment("R4B_TARGET_VISITS"))) if OS.has_environment("R4B_TARGET_VISITS") else 2
	info["visits"]=visits
	info["godot_shader_cache_enabled"]=ProjectSettings.get_setting("rendering/shader_compiler/shader_cache/enabled",true)
	for pass_id in visits:
		visit=pass_id
		for spec in sections:
			section=spec.name
			var points: PackedVector3Array=spec.points
			player.position=points[0]+Vector3.UP*0.85;player.velocity=Vector3.ZERO
			player._camera_pitch=0.0
			var d:=points[1]-points[0];player.rotation.y=atan2(-d.x,-d.z)
			player.reset_physics_interpolation()
			game._cycle_time=spec.clock
			game.get_node("WeatherDirector").set_qa_weather_clock(spec.clock)
			windows.append({"visit":visit,"section":section,"points":str(points),"first_row":rows.size(),"clock":spec.clock})
			print("R4B_TARGET ",visit," ",section," points=",points.size())
			previous=Time.get_ticks_usec();start_ticks=physics_ticks
			RenderingServer.frame_pre_draw.connect(begin_draw);RenderingServer.frame_post_draw.connect(sample)
			for i in 12:await physics_frame
			for i in range(1,points.size()):
				await walk(points[i])
				if not failures.is_empty():break
			Input.action_release("move_forward")
			for i in 12:await physics_frame
			RenderingServer.frame_pre_draw.disconnect(begin_draw);RenderingServer.frame_post_draw.disconnect(sample)
			windows[-1]["end_row"]=rows.size()
			FileAccess.open(out+"/profile.json",FileAccess.WRITE).store_string(JSON.stringify({"info":info,"columns":["visit","section","wall_ms","draw_span_ms","process_ms","physics_ms","render_cpu_ms","render_gpu_ms","draws","x","y","z","physics_ticks","prior_observer_ms"],"windows":windows,"frames":rows,"failures":failures}))
			if not failures.is_empty():break
		if not failures.is_empty():break
	print("R4B_TARGET_", "PASS" if failures.is_empty() else "FAIL", " ",failures)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
