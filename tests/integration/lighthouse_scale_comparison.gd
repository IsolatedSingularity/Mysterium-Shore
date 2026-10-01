extends SceneTree
## Fixed playable cameras and bounded apparent-scale comparison, no auto approval.
const OUT := "res://artifacts/qa/r1-fourth/comparison/selected/"
var game: Node3D
var records: Array=[]
func _initialize()->void:call_deferred("run")
func run()->void:
	if DisplayServer.get_name()=="headless":quit(2);return
	if not FileAccess.file_exists("res://artifacts/qa/r1-fourth/history/historical_lighthouse.gd"):
		push_error("Run python tools/qa/r1_fourth_evidence.py prepare first");quit(2);return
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
		["finale",Vector3(60,-90,245),1.0,1.0],
		["descent",world.get_node("Abyss").route_point(0.55)+Vector3.UP*0.85,1.0,0.15],
		["chasm",Vector3(60,-110,245),1.0,0.3],
		["horizon",Vector3(-20,1,28),0.0,0.0]]
	# Frozen coast/watch headings; finale looks through the actual opening.
	# Every variant uses identical camera origins, headings and FOV.
	var directions=[Vector3(-0.660096,0.521982,0.540193),Vector3(-0.660137,0.522052,0.540075),Vector3(-0.660259,0.522094,0.539885),Vector3(-0.165301,0.976941,0.135137),Vector3(-60,139.2,-49).normalized(),Vector3(-0.25,0.95,0.18).normalized(),Vector3(-60,160,-49).normalized(),Vector3(-0.76,0.16,0.63).normalized()]
	var current:=world.get_node("LighthouseLandmark") as ShoreLighthouse
	var historical:Node3D=load("res://artifacts/qa/r1-fourth/history/historical_lighthouse.gd").new()
	game.add_child(historical);historical.build()
	for spec in [["E8-history",8.0,1.0],["E16-history",16.0,1.0],["E11-D105",11.0,1.05],["E12-D105",12.0,1.05],["E13-D105",13.0,1.05],["E11-D110",11.0,1.10],["E12-D110",12.0,1.10],["E13-D110",13.0,1.10],["E14-D105",14.0,1.05],["E14-D110",14.0,1.10]]:
		var old:bool=String(spec[0]).ends_with("history")
		var tower:Node3D=historical if old else current
		current.visible=not old;current.set_process(not old)
		historical.visible=old;historical.set_process(old)
		tower.apparent_scale=spec[1]
		tower.landmark_position=Vector3(-464380.0*spec[2],-90.0,379940.0*spec[2])
		for i in views.size():
			var view:Array=views[i]
			tower.finale_pressure=view[3]
			ShoreRedSeaState.rise=24.0 if view[3]==1.0 else 0.0
			game._frame_target(view[1],view[1]+Vector3.UP*0.8+directions[i]*100000)
			game.get_node("ChasmProgression").force_influence_for_qa(view[2])
			tower.update_abyss_watch(view[2],eye.global_position)
			for frame in 30:await process_frame
			await RenderingServer.frame_post_draw
			var name:String=spec[0]+"-"+view[0]
			root.get_texture().get_image().save_png(OUT+name+".png")
			var metrics:=await mask(tower,eye,name)
			metrics.merge({"variant":spec[0],"apparent_scale":spec[1],"view":view[0],"camera":str(eye.global_transform),"fov":eye.fov,"joint_limit_deg":rad_to_deg(tower.MAX_SPINE_JOINT),"joint_angles":str(tower._spine_angles),"section_length":tower.spine_length,"distance_multiplier":spec[2],"landmark_position":str(tower.landmark_position),"source":"4728c775" if old else "fourth working candidate","body_radius_scale":tower.body_radius_scale,"crown_radius_scale":tower.lantern_radius_scale,"crown_axial_scale":tower.lantern_axial_scale,"foundation_height":tower.foundation_height,"foundation_radius":1600*tower.body_radius_scale if old else tower.foundation_radius,"render_scale":tower.render_scale,"head_pose":str(tower._head_pose)})
			records.append(metrics)
			print("SCALE_CAPTURE ",name," occupancy=",metrics.occupancy)
	var file:=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE);file.store_string(JSON.stringify(records,"  "));file.close()
	print("SCALE_COMPARISON_PASS variants=10 cameras=8")
	await game._quit_cleanly(0)
func mask(tower:Node3D,eye:Camera3D,label:String)->Dictionary:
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
