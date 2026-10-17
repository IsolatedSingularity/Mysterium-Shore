extends SceneTree
## Read-only site and cover survey on the producing source.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var out := OS.get_environment("R4B_SITE_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	for i in 20: await process_frame
	var world=game.get_node("ShoreWorld")
	var ground=world.get_node("Terrain").ground
	var player=game.get_node("Player")
	player.set_physics_process(false)
	var space=world.get_world_3d().direct_space_state
	var sites=[]
	for z in [104.0,110.0,116.0,122.0,128.0]:
		for offset in [-7.0,-9.0,-11.0]:
			var x: float=world.road_center(z)+offset
			var h: float=ground.height(x,z)
			var gradient:=Vector2((ground.height(x+0.25,z)-ground.height(x-0.25,z))*2.0,(ground.height(x,z+0.25)-ground.height(x,z-0.25))*2.0)
			var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,h+0.1,z),Vector3(x,180,z)))
			sites.append({"position":Vector3(x,h,z),"offset":offset,"gradient":gradient,"roof":str(hit.get("position","open")),"normal":Vector3(-gradient.x,1,-gradient.y).normalized()})
	var route=world.get_node("Abyss/DescentRoute").route_points
	var cover=[]
	for i in route.size():
		var p: Vector3=route[i]+Vector3.UP*2.0
		var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+Vector3.UP*180))
		cover.append({"index":i,"feet":route[i],"roof":str(hit.get("position","open")),"owner":str(hit.get("collider","none"))})
	var specs=[
		["opening",player.position,Vector3.ZERO],
		["site",Vector3(world.road_center(116)-3.4,0.85,116),Vector3(world.road_center(118)-9,-0.9,118)],
		["shelter-entry",route[0]+Vector3.UP*0.85,route[5]+Vector3.UP],
		["shelter-inner",route[12]+Vector3.UP*0.85,route[15]+Vector3.UP]]
	var views=[]
	for spec in specs:
		if spec[0]!="opening": game._frame_target(spec[1],spec[2])
		for i in 20: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+spec[0]+".png")
		views.append({"name":spec[0],"camera":str(player.get_node("FirstPersonCamera").global_transform),"weather":game._weather.get_state()})
	FileAccess.open(out+"/survey.json",FileAccess.WRITE).store_string(JSON.stringify({"sites":sites,"route_cover":cover,"views":views},"  "))
	await game._quit_cleanly(0)
