extends SceneTree
var game: Node3D
var out:="res://artifacts/r5a-review/motion/"
var frame_records: Array=[]
func _initialize() -> void:run.call_deferred()
func run() -> void:
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var player=game.get_node("Player");player._automated_input=true
	var ocean=game.get_node("ShoreWorld/Ocean")
	var eye=ocean.signals.amber.node.get_node("LivingEye")
	var brain=ocean.signals.green.node.get_node("LivingBrain")
	var inventory=[]
	for organ in [eye,brain]:
		for mesh in organ.model.find_children("*","MeshInstance3D",true,false):
			assert(mesh.transform.basis.determinant()>0)
			for surface in mesh.mesh.get_surface_count():
				var arrays=mesh.mesh.surface_get_arrays(surface)
				inventory.append({"organ":organ.kind,"mesh":mesh.name,"bounds":str(mesh.get_aabb()),"vertices":arrays[Mesh.ARRAY_VERTEX].size(),"indices":arrays[Mesh.ARRAY_INDEX].size(),"uv_count":arrays[Mesh.ARRAY_TEX_UV].size() if arrays[Mesh.ARRAY_TEX_UV]!=null else 0,"transform":str(mesh.transform)})
	var start_moves: int=eye.movement_count
	var brain_height: float=brain.global_position.y
	for id in ["amber","green"]:
		var organ=eye if id=="amber" else brain
		for distance in ["near","medium"]:
			var target: Vector3=ocean.signals[id].node.global_position+Vector3.UP*(.5 if id=="green" else 0.0)
			var offset:=Vector3(1.3,.15,1.3) if distance=="near" else Vector3(3.5,1.0,4.0)
			game._frame_target(target+offset,target);player.set_physics_process(false)
			var label: String=id+"-"+distance
			DirAccess.make_dir_recursive_absolute(out+label)
			var started:=Time.get_ticks_msec();var next_frame:=started;var i:=0
			while Time.get_ticks_msec()-started<5000:
				await process_frame
				if Time.get_ticks_msec()<next_frame:continue
				await RenderingServer.frame_post_draw
				var now:=Time.get_ticks_msec()
				var filename: String=label+"/%05d.png"%i
				root.get_texture().get_image().save_png(out+filename)
				frame_records.append({"file":filename,"clip":label,"elapsed_ms":now-started,"age":organ.age,"rotation":str(eye.globe.quaternion),"brain_y":brain.global_position.y})
				i+=1;next_frame=now+33
	assert(eye.movement_count>start_moves+8,"Eye lacks irregular gaze transitions")
	assert(absf(brain.global_position.y-brain_height)<.001,"Brain contact follows water bob")
	assert(ocean.signals.size()==3 and not ocean.signals.amber.collected and not ocean.signals.green.collected)
	FileAccess.open(out+"frames.json",FileAccess.WRITE).store_string(JSON.stringify(frame_records,"  "))
	FileAccess.open(out+"inventory.json",FileAccess.WRITE).store_string(JSON.stringify(inventory,"  "))
	print("ORGAN_RUNTIME_CHECK_PASS moves=",eye.movement_count-start_moves," grounded_delta=",brain.global_position.y-brain_height," clips=4; not a performance run")
	await game._quit_cleanly(0)
