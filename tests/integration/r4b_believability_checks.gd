extends SceneTree
var failures: Array[String]=[]
func _initialize() -> void: run.call_deferred()
func check(ok: bool,message: String) -> void:
	if not ok: failures.append(message);push_error(message)
func run() -> void:
	var out:=OS.get_environment("R4B_BELIEVABILITY_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var player=game.get_node("Player")
	player._automated_input=true;player.set_physics_process(false)
	var terrain=game.get_node("ShoreWorld/Terrain")
	var space=terrain.get_world_3d().direct_space_state
	var terrain_exclude: Array[RID]=[player.get_rid()]
	# Compare the sand mesh to its own collision, not the separate authored rock outcrop above it.
	for body in game.find_children("*","StaticBody3D",true,false):
		if body!=terrain.get_node("ShingleShore/ShingleShoreCollision"): terrain_exclude.append(body.get_rid())
	var max_error:=0.0
	var samples:=0
	var mismatches=[]
	for ix in 23:
		for iz in 41:
			var x:=-16.5+float(ix)*0.5;var z:=19.0+float(iz)*0.5
			var height: float=terrain.ground.height(x,z)
			var q:=PhysicsRayQueryParameters3D.create(Vector3(x,height+0.2,z),Vector3(x,height-0.3,z))
			q.exclude=terrain_exclude
			var hit: Dictionary=space.intersect_ray(q)
			if hit.is_empty():check(false,"beach collision missing");continue
			max_error=maxf(max_error,absf(hit.position.y-height));samples+=1
			if absf(hit.position.y-height)>0.003: mismatches.append({"x":x,"z":z,"ground":height,"hit":str(hit.position),"owner":str(hit.collider.get_path())})
	check(max_error<0.003,"shared beach render/ground/collision within 3 mm")
	# Walk the actual sloping sand and return, using the unchanged production capsule.
	player.position=Vector3(-12,terrain.ground.height(-12,23)+0.85,23)
	player.velocity=Vector3.ZERO;player.set_physics_process(true);player.reset_physics_interpolation()
	var walk=[]
	for target in [Vector2(-12,34),Vector2(-12,23)]:
		Input.action_press("move_forward")
		var reached:=false
		for i in 720:
			var d: Vector2=target-Vector2(player.position.x,player.position.z)
			if d.length()<0.25: reached=true;break
			player.rotation.y=atan2(-d.x,-d.y)
			await physics_frame
		Input.action_release("move_forward")
		walk.append({"reached":reached,"position":str(player.position),"floor":player.is_on_floor()})
		check(reached and player.is_on_floor(),"two-way ordinary beach walking")
	check(is_equal_approx(player.get_node("FirstPersonCamera").fov,69.0),"FOV preserved")
	check(root.content_scale_size==Vector2i(480,270),"native raster preserved")
	var bus:=AudioServer.get_bus_index("RainContacts")
	check(bus>=0 and AudioServer.get_bus_send(bus)=="Environment","material bus belongs to ambience Environment")
	var voices: Dictionary=game._ambience._weather_contacts.voices
	check(voices.size()==4,"bounded recorded material voices")
	for surface in voices:
		check(voices[surface].stream!=null and voices[surface].stream.get_length()>1.0,"real material stream "+surface)
	FileAccess.open(out+"/checks.json",FileAccess.WRITE).store_string(JSON.stringify({"mismatches":mismatches,"failures":failures,"beach_samples":samples,"max_collision_error_m":max_error,"walk":walk,"limits":"Engineering checks only; no visual or listening acceptance."},"  "))
	print("BELIEVABILITY_CHECKS ","PASS" if failures.is_empty() else "FAIL", " max_error=",max_error)
	await game._quit_cleanly(0 if failures.is_empty() else 2)
