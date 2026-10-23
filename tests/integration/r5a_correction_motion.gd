extends SceneTree
var game:Node3D
var rows:Array=[]
var events:Array=[]
var out:="res://artifacts/r5a-correction/motion/"
func _initialize() -> void:run.call_deferred()
func run() -> void:
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var player=game.get_node("Player");player._automated_input=true
	var ocean=game.get_node("ShoreWorld/Ocean")
	var eye=ocean.signals.amber.node.get_node("LivingEye")
	var brain=ocean.signals.green.node.get_node("LivingBrain")
	var brain_y:float=brain.global_position.y
	for organ in [eye,brain]:
		organ.phase_event.connect(func(phase,region,strength):events.append({"id":organ.kind,"phase":phase,"region":region,"strength":strength,"age":organ.age}))
		assert(not organ.deformers.is_empty(),"Authored deformation missing")
	for id in ["amber","green"]:
		var organ=eye if id=="amber" else brain
		var target:Vector3=ocean.signals[id].node.global_position+Vector3.UP*(.5 if id=="green" else 0.0)
		game._frame_target(target+Vector3(1.3,.15,1.3),target);player.set_physics_process(false)
		DirAccess.make_dir_recursive_absolute(out+id)
		var begin:=Time.get_ticks_msec();var next:=begin;var index:=0
		while Time.get_ticks_msec()-begin<8000:
			await process_frame
			assert(absf(eye.globe.rotation.x)<=.221 and absf(eye.globe.rotation.y)<=.401,"Gaze exceeds bounds")
			assert(absf(brain.global_position.y-brain_y)<.001,"Brain contact drifts")
			if Time.get_ticks_msec()<next:continue
			await RenderingServer.frame_post_draw
			var now:=Time.get_ticks_msec();var file:String=id+"/%05d.png"%index
			root.get_texture().get_image().save_png(out+file)
			var weights=[]
			for mesh in organ.deformers:
				for i in mesh.mesh.get_blend_shape_count():weights.append(mesh.get_blend_shape_value(i))
			rows.append({"file":file,"clip":id,"elapsed_ms":now-begin,"age":organ.age,"rotation":str(eye.globe.quaternion),"weights":weights,"brain_y":brain.global_position.y})
			index+=1;next=now+33
	FileAccess.open(out+"frames.json",FileAccess.WRITE).store_string(JSON.stringify(rows,"  "))
	FileAccess.open(out+"events.json",FileAccess.WRITE).store_string(JSON.stringify(events,"  "))
	assert(events.any(func(e):return e.phase=="gaze_stop"))
	assert(events.any(func(e):return e.phase=="pressure_release"))
	print("ORGAN_MOTION_BOUNDS_PASS events=",events.size()," grounded_delta=",brain.global_position.y-brain_y,"; capture timing is not performance")
	await game._quit_cleanly(0)
