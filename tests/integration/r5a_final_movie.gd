extends SceneTree
var game: Node3D
var events: Array = []
var frames: Array = []
var id := "amber"
var out := "res://artifacts/r5a-final/movie-amber.json"
func _initialize() -> void: run.call_deferred()
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--organ="):id=arg.trim_prefix("--organ=")
	out="res://artifacts/r5a-final/movie-"+id+".json"
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var player=game.get_node("Player");player._automated_input=true;player.set_physics_process(false)
	var ocean=game.get_node("ShoreWorld/Ocean")
	var organ=ocean.signals[id].node.get_node("LivingEye" if id=="amber" else "LivingBrain")
	organ._process(0)
	var target:Vector3=organ.global_position
	var offset:=Vector3(1.7,.4,1.3) if id=="amber" else Vector3(2,.4,1.2)
	game._frame_target(target+offset,target)
	var camera=player.get_node("FirstPersonCamera")
	camera.global_position=target+offset;camera.look_at(target)
	var camera_transform:Transform3D=camera.global_transform
	var start:=Engine.get_process_frames()
	organ.phase_event.connect(func(phase,region,strength):events.append({"phase":phase,"region":region,"strength":strength,"frame":Engine.get_process_frames()-start,"age":organ.age}))
	for frame in 2880:
		await process_frame
		assert(camera.global_transform.is_equal_approx(camera_transform),"Stationary movie camera moved")
		if frame==2400:Input.action_press("interact")
		if frame==2410:Input.action_release("interact")
		var weights=[]
		for mesh in organ.deformers:
			for i in mesh.mesh.get_blend_shape_count():weights.append(mesh.get_blend_shape_value(i))
		frames.append({"frame":frame,"age":organ.age,"gaze":str(organ.globe.quaternion) if id=="amber" else "","weights":weights,"collected":ocean.signals[id].collected,"body_playing":organ.voice.body.playing,"tail_playing":organ.voice.tail.playing})
	var pickups=events.filter(func(e):return e.phase=="pickup")
	var cessation=events.filter(func(e):return e.phase=="cessation")
	var passed:bool=pickups.size()==1 and cessation.size()==1 and not organ.voice.body.playing and not organ.voice.tail.playing
	var result={"organ":id,"capture_fps":120,"method":"Godot Movie Maker fixed 1/120s step; synchronized actual mixer output; NOT realtime performance","start_engine_frame":start,"stationary_frames":2880,"pickup_input_frame":2400,"camera":str(camera_transform),"frames":frames,"events":events,"voice_events":organ.voice.played,"exactly_once_and_silent_after_tail":passed,"engine":Engine.get_version_info()}
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("FRAME_ACCURATE_MOVIE ",id," start=",start," pickup_once_and_silent=",passed)
	await game._quit_cleanly(0 if passed else 2)
