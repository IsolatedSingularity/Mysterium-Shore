extends SceneTree
var game:Node3D
var result:Dictionary={}
var out:="res://artifacts/r5a-final/performance.json"
func _initialize() -> void:run.call_deferred()
func stats(values:Array) -> Dictionary:
	values.sort();var total:=0.0
	for v in values:total+=v
	return {"frames":values.size(),"mean_ms":total/values.size(),"p95_ms":values[ceili(values.size()*.95)-1],"p99_ms":values[ceili(values.size()*.99)-1],"max_ms":values[-1],"over_16_67ms":values.filter(func(v):return v>1000.0/60.0).size(),"p95_60":values[ceili(values.size()*.95)-1]<=1000.0/60.0,"all_frames_60":values[-1]<=1000.0/60.0,"p95_stretch144":values[ceili(values.size()*.95)-1]<=1000.0/144.0}
func sample(label:String,seconds:float) -> void:
	var start:=Time.get_ticks_usec();var last:=start;var values=[];var slow=[]
	while Time.get_ticks_usec()-start<seconds*1000000:
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec();var ms:=(now-last)/1000.0;values.append(ms);last=now
		if ms>1000.0/60.0:slow.append({"elapsed_ms":(now-start)/1000.0,"frame_ms":ms,"process_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000,"physics_ms":Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)*1000,"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)})
	result[label]=stats(values);result[label]["outliers"]=slow
func run() -> void:
	assert(DisplayServer.get_name()!="headless")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.trim_prefix("--out=")
	Engine.max_fps=0;seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var player=game.get_node("Player");player._automated_input=true
	var ocean=game.get_node("ShoreWorld/Ocean")
	for id in ["amber","green"]:
		var organ=ocean.signals[id].node.get_node("LivingEye" if id=="amber" else "LivingBrain")
		organ._process(0)
		var target:Vector3=organ.global_position
		game._frame_target(target+Vector3(2,.4,1.2),target);player.set_physics_process(false)
		var camera=player.get_node("FirstPersonCamera");camera.global_position=target+Vector3(2,.4,1.2);camera.look_at(target)
		await sample(id+"-first-encounter",3.0)
		await sample(id+"-warmed",5.0)
		organ.visible=false;organ.set_process(false);organ.voice.body.stop()
		await sample(id+"-hidden-control",4.0)
		organ.visible=true;organ.set_process(true)
		await sample(id+"-warmed-repeat",5.0)
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	for pass_index in 2:
		player.position=trail.route[4]+Vector3.UP*.9;player.velocity=Vector3.ZERO;player.set_physics_process(true)
		for i in 10:await physics_frame
		var toward:Vector3=trail.route[5]-player.position;player.rotation.y=atan2(-toward.x,-toward.z);player._camera_pitch=.1
		Input.action_press("move_forward")
		await sample("walking-first-encounter" if pass_index==0 else "walking-warmed",4.0)
		Input.action_release("move_forward")
	result["method"]="480x270; uncapped; cache setting recorded separately; first encounter after standard game startup, NOT cache-disabled cold GPU; no screenshots/readback during timed windows; real movement and live blend shapes; p95 and strict all-frame 60 fps reported separately; p95 144 stretch is not a minimum guarantee"
	result["engine"]=Engine.get_version_info();result["adapter"]=RenderingServer.get_video_adapter_name();result["renderer"]=RenderingServer.get_current_rendering_method()
	result["shader_cache_enabled"]=ProjectSettings.get_setting("rendering/shader_compiler/shader_cache/enabled")
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("FOCUSED_PERFORMANCE_COMPLETE ",JSON.stringify(result))
	await game._quit_cleanly(0)
