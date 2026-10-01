extends SceneTree
## Fixed playable cameras and bounded apparent-scale comparison, no auto approval.
const OUT := "res://artifacts/qa/r1-revision/comparison-final/"
var game: Node3D
var records: Array=[]
func _initialize()->void:call_deferred("run")
func run()->void:
	if DisplayServer.get_name()=="headless":quit(2);return
	DirAccess.make_dir_recursive_absolute(OUT)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate();root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	if game.has_node("HUDLayer/ControlHint"):game.get_node("HUDLayer/ControlHint").hide()
	var world:=game.get_node("ShoreWorld")
	var eye:=game.get_node("Player/FirstPersonCamera") as Camera3D
	var views=[
		["spawn",Vector3(world.road_center(-31)-0.8,1.08,-31),0.0,0.0],
		["coastal",Vector3(-20,1,28),0.0,0.0],
		["acquisition",Vector3(world.road_center(100),1,100),0.6,0.0],
		["watch",Vector3(world.road_center(139),0.85,139),1.0,0.0],
		["finale",Vector3(60,-90,245),1.0,1.0]]
	# Frozen headings from rejected da3095a, same origins/FOV for every variant.
	var directions=[Vector3(-0.660096,0.521982,0.540193),Vector3(-0.660137,0.522052,0.540075),Vector3(-0.660259,0.522094,0.539885),Vector3(-0.165301,0.976941,0.135137),Vector3(-0.066421,0.996316,-0.054244)]
	for spec in [["distributed-1x",1.0],["A",1.35],["B",1.7],["C",2.1]]:
		var tower:=world.get_node("LighthouseLandmark") as ShoreLighthouse
		tower.apparent_scale=spec[1]
		for i in views.size():
			var view:Array=views[i]
			tower.finale_pressure=view[3]
			ShoreRedSeaState.rise=24.0 if view[3]==1.0 else 0.0
			game._frame_target(view[1],view[1]+Vector3.UP*0.8+directions[i]*100000)
			game.get_node("ChasmProgression").force_influence_for_qa(view[2])
			for frame in 30:await process_frame
			await RenderingServer.frame_post_draw
			var name:String=spec[0]+"-"+view[0]
			root.get_texture().get_image().save_png(OUT+name+".png")
			var metrics:=await mask(tower,eye,name)
			metrics.merge({"variant":spec[0],"apparent_scale":spec[1],"view":view[0],"camera":str(eye.global_transform),"fov":eye.fov,"joint_limit_deg":rad_to_deg(tower.MAX_SPINE_JOINT),"joint_angles":str(tower._spine_angles),"section_length":tower.spine_length,"target_error_nominal":tower.pose_target_error})
			records.append(metrics)
			print("SCALE_CAPTURE ",name," occupancy=",metrics.occupancy)
	var file:=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE);file.store_string(JSON.stringify(records,"  "));file.close()
	print("SCALE_COMPARISON_PASS variants=4 cameras=5")
	await game._quit_cleanly(0)
func mask(tower:ShoreLighthouse,eye:Camera3D,label:String)->Dictionary:
	var vp:=SubViewport.new();vp.size=Vector2i(480,270);vp.world_3d=eye.get_world_3d();vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
	var camera:=Camera3D.new();camera.fov=eye.fov;camera.near=eye.near;camera.far=eye.far;camera.cull_mask=2;vp.add_child(camera);camera.global_transform=eye.global_transform;camera.make_current()
	var shader:=Shader.new();shader.code="shader_type spatial;render_mode unshaded,cull_disabled,fog_disabled;void fragment(){ALBEDO=vec3(0.0,1.0,0.0);}"
	var mat:=ShaderMaterial.new();mat.shader=shader
	var originals:Dictionary={}
	for mesh in tower._rig.find_children("*","MeshInstance3D",true,false):
		if mesh.name in ["LighthouseBeam","WaveBrokenReef"]:continue
		originals[mesh]=[mesh.material_override,mesh.layers];mesh.material_override=mat;mesh.layers=2
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	var frame:=vp.get_texture().get_image()
	var pixels:=0
	var lo:=Vector2i(480,270);var hi:=Vector2i(-1,-1)
	for y in 270:
		for x in 480:
			var c:=frame.get_pixel(x,y)
			if c.g>0.9 and c.r<0.05 and c.b<0.05:
				pixels+=1;lo=lo.min(Vector2i(x,y));hi=hi.max(Vector2i(x,y))
	frame.save_png(OUT+label+"-mask.png")
	for mesh in originals:mesh.material_override=originals[mesh][0];mesh.layers=originals[mesh][1]
	vp.queue_free();await process_frame
	return {"occupancy":float(pixels)/(480*270),"bounds_min":str(lo),"bounds_max":str(hi),"kind":"projected solid footprint before terrain/weather occlusion"}
