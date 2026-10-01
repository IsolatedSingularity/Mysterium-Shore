extends SceneTree
## Six playable views before expensive QA. No occupancy-based art verdict.
const OUT := "res://artifacts/qa/r1-sixth/"
var game: Node3D
var records: Array = []
var stage := "final-review"

func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="): stage=arg.trim_prefix("--stage=")
	DirAccess.make_dir_recursive_absolute(OUT+stage)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate();root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	var world:=game.get_node("ShoreWorld")
	var eye:=game.get_node("Player/FirstPersonCamera") as Camera3D
	var current:=world.get_node("LighthouseLandmark") as ShoreLighthouse
	var history:Node3D=load("res://artifacts/qa/r1-sixth/history/historical_lighthouse.gd").new()
	game.add_child(history);history.build();history.set_process(false)
	current.set_process(false)
	var views := [
		["00-spawn",game.get_node("Player").position,0.0,-1.0],
		["01-coast",Vector3(-20,1,28),0.0,-1.0],
		["02-approach",Vector3(world.road_center(114),1,114),ShoreChasmProgression.influence_for_z(114),-1.0],
		["03-rim",Vector3(world.road_center(139),0.85,139),1.0,-1.0],
		["04-deep",Vector3(60,-110,245),1.0,-1.0],
		["05-finale",Vector3(60,-86,245),1.0,37.0]]
	for view in views:
		eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT;eye.rotation=Vector3.ZERO
		game._frame_target(view[1],view[1]+Vector3.FORWARD)
		var ritual:=game.get_node("ShoreRitual")
		ritual.reset_effects()
		if view[3]>=0: ritual._begin();ritual._physics_process(view[3])
		game.get_node("ChasmProgression").force_influence_for_qa(view[2])
		current._sync_pose()
		# Free-look only: keep the actual player eye and ordinary FOV/near plane.
		# The coast includes a low horizon; later views look at the bending crown.
		var direction:Vector3=(current._watch_origin.global_position-eye.global_position).normalized()
		if view[0]=="00-spawn":direction=Vector3(0,-0.04,1).normalized()
		if view[0]=="01-coast":direction=Vector3(current.landmark_position.x,100000,current.landmark_position.z).normalized()
		if view[0] in ["04-deep","05-finale"]:direction=(Vector3(0,0,196)-eye.global_position).normalized()
		game._frame_target(view[1],eye.global_position+direction*10000)
		eye.rotation.x=clampf(eye.rotation.x,-ShorePlayer.PITCH_LIMIT,ShorePlayer.PITCH_LIMIT)
		game.get_node("ChasmProgression").force_influence_for_qa(view[2])
		for variant in ["reference","candidate"]:
			var tower:Node3D=history if variant=="reference" else current
			current.visible=variant=="candidate";history.visible=variant=="reference"
			history.finale_pressure=current.finale_pressure
			tower.update_abyss_watch(view[2],eye.global_position)
			for i in 12: await process_frame
			await RenderingServer.frame_post_draw
			var path:String=stage+"/"+variant+"-"+view[0]+".png"
			var frame:=root.get_texture().get_image()
			if frame.get_size()!=Vector2i(480,270) or frame.save_png(OUT+path)!=OK:
				push_error("RECOVERY_CAPTURE_FAIL "+path);await game._quit_cleanly(2);return
			if eye.global_position.distance_to(view[1]+Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT)>0.01:
				push_error("RECOVERY_CAPTURE_FAIL nonplayable camera");await game._quit_cleanly(2);return
			var row:Dictionary={"file":path,"variant":variant,"view":view[0],"player":str(view[1]),"eye":str(eye.global_transform),"fov":eye.fov,"near":eye.near,"influence":view[2],"pressure":tower.finale_pressure,"ritual_age":view[3],"base":str(tower.landmark_position),"apparent_scale":tower.apparent_scale,"spine_angles":str(tower._spine_angles),"head":str(tower._head_pose),"neck":str(tower._neck_pose)}
			if tower.has_method("attention_metrics"):row.merge(tower.attention_metrics())
			records.append(row)
			print("RECOVERY_VIEW ",path)
	var f:=FileAccess.open(OUT+stage+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"created_utc":Time.get_datetime_string_from_system(true),"engine":Engine.get_version_info(),"reference":"4728c775e1ac1d0bee3130d9a2ec70663bcde229","human_approved":false,"frames":records},"  "));f.close()
	print("RECOVERY_CAPTURED playable_views=",views.size()," variants=2")
	await game._quit_cleanly(0)
