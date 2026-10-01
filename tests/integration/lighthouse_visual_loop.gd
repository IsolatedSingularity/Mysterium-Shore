extends SceneTree
## Bounded A/B/C visual loop. Art decisions remain outside this harness.
const OUT := "res://artifacts/qa/r1-fifth/"
var game: Node3D
var tower: ShoreLighthouse
var eye: Camera3D
var records: Array=[]
var stage := "a"
var failed := false

func _initialize()->void:call_deferred("run")
func run()->void:
	if DisplayServer.get_name()=="headless":quit(2);return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--stage="):stage=arg.trim_prefix("--stage=")
	DirAccess.make_dir_recursive_absolute(OUT+stage)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate();root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	eye=game.get_node("Player/FirstPersonCamera")
	var world:=game.get_node("ShoreWorld")
	var variants:Array=[["vertical",850000.0,5.0],["needle",850000.0,5.0]] if stage=="a" else [["selected",950000.0,4.8]]
	if stage.begins_with("b"):variants=[["D950-A4.2",950000.0,4.2],["D950-A4.5",950000.0,4.5],["D950-A4.8",950000.0,4.8]]
	for spec in variants:
		var old:=world.get_node("LighthouseLandmark")
		world.remove_child(old);old.queue_free()
		tower=ShoreLighthouse.new()
		tower.landmark_position=Vector3(-0.773963,0,0.633231)*float(spec[1]);tower.landmark_position.y=-90
		tower.apparent_scale=spec[2]
		if spec[0]=="needle":
			tower.foundation_radius=12500;tower.lower_body_radii=Vector3(8500,8100,7600);tower.upper_body_radii=Vector2(7200,4500)
			tower.joint_axial_ratio=0.30;tower.lantern_radius_scale=20;tower.lantern_axial_scale=600000;tower.gallery_radius=18000
		world.add_child(tower);tower.build();tower.set_process(false)
		world._lighthouse=tower;game.get_node("ShoreRitual")._lighthouse=tower
		if stage.begins_with("c"):
			await capture("01-coast",Vector3(-20,1,28),0,0,Vector3(-0.660137,0.522052,0.540075),false)
			await capture("02-acquisition",Vector3(world.road_center(114),1,114),0.65,0,Vector3(-0.660137,0.522052,0.540075),false)
			await capture("03-rim",Vector3(world.road_center(139),0.85,139),1,0,Vector3(-0.42,0.84,0.34).normalized(),false)
			var descent:Vector3=world.get_node("Abyss").route_point(0.55)+Vector3.UP*0.85
			await capture("04-descent",descent,1,0,(Vector3(0,50,196)-descent).normalized(),false,-1)
			for state in [["05-deep-before",-1.0],["06-ritual-start",0.0],["07-mid-rise",19.0],["08-finale",37.0]]:
				var surge:=smoothstep(ShoreExperience.FLOOD_START_SECONDS,ShoreExperience.FLOOD_END_SECONDS,float(state[1])) if state[1]>=0 else 0.0
				var at:=Vector3(60,-110+surge*24,245)
				await capture(state[0],at,1,0,(Vector3(0,50,196)-at).normalized(),false,state[1])
			continue
		await capture(spec[0]+"-coast",Vector3(-20,1,28),0,0,Vector3(-0.660137,0.522052,0.540075),false)
		await capture(spec[0]+"-rim",Vector3(world.road_center(139),0.85,139),1,0,Vector3(-0.165301,0.976941,0.135137),false)
		if stage=="a":
			await capture(spec[0]+"-profile",Vector3(60,-110,245),1,1,Vector3(-60,160,-49).normalized(),true)
		else:
			await capture(spec[0]+"-chasm",Vector3(60,-110,245),1,0.3,Vector3(-60,160,-49).normalized(),false)
			await capture(spec[0]+"-finale",Vector3(60,-86,245),1,1,Vector3(-60,136,-49).normalized(),false)
	var f:=FileAccess.open(OUT+stage+"/manifest.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"engine":Engine.get_version_info(),"stage":stage,"created_utc":Time.get_datetime_string_from_system(true),"human_approved":false,"frames":records},"  "));f.close()
	print("VISUAL_LOOP_","FAIL" if failed else "CAPTURED"," stage=",stage," views=",records.size())
	await game._quit_cleanly(2 if failed else 0)

func capture(label:String,at:Vector3,influence:float,pressure:float,direction:Vector3,diagnostic:bool,ritual_age:float=-2)->void:
	eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT;eye.rotation=Vector3.ZERO;eye.near=0.16
	game._frame_target(at,at+Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT+direction*10000)
	game.get_node("ChasmProgression").force_influence_for_qa(influence)
	tower.finale_pressure=pressure
	ShoreRedSeaState.rise=24.0 if pressure==1.0 else 0.0
	if ritual_age>=-1:
		var ritual:=game.get_node("ShoreRitual")
		ritual.reset_effects()
		if ritual_age>=0:ritual._begin()
		ritual._physics_process(maxf(0,ritual_age))
		pressure=tower.finale_pressure
	tower._sync_pose()
	if diagnostic:
		var scale:=tower.render_scale*tower.apparent_scale
		var center:Vector3=tower._rig.global_position+Vector3.UP*170000*scale
		eye.global_position=center+(tower._head_pose.basis.x*400000+Vector3.UP*120000)*scale
		eye.look_at(center,Vector3.UP);eye.near=10
	for i in 12:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+stage+"/"+label+".png")
	var metrics:=await footprint(label)
	metrics.merge({"file":label+".png","player_eye":str(tower._watcher_position),"camera":str(eye.global_transform),"fov":eye.fov,"near":eye.near,"diagnostic":diagnostic,"influence":influence,"pressure":pressure,"production_ritual_age":ritual_age,"landmark_position":str(tower.landmark_position),"apparent_scale":tower.apparent_scale,"head_pose":str(tower._head_pose),"neck_pose":str(tower._neck_pose),"spine_angles":str(tower._spine_angles),"geometry":{"foundation_radius":tower.foundation_radius,"lower_radii":str(tower.lower_body_radii),"upper_radii":str(tower.upper_body_radii),"joint_axial_ratio":tower.joint_axial_ratio,"gallery_radius":tower.gallery_radius,"lantern_radius_scale":tower.lantern_radius_scale,"lantern_axial_scale":tower.lantern_axial_scale}})
	if tower.has_method("attention_metrics"):metrics.merge(tower.attention_metrics())
	if stage.begins_with("c"):
		var valid:bool=metrics.gross_residual_degrees<1.0 and metrics.gimbal_correction_degrees<15.0
		if influence==1.0:valid=valid and metrics.beam_dot>0.9999
		if label in ["01-coast","02-acquisition"]:valid=valid and not metrics.crown.clipped and metrics.crown.occupancy>0.003
		if not valid:failed=true;push_error("VISUAL_LOOP objective gaze/framing failure: "+label)
	records.append(metrics)
	print("LOOP_VIEW ",label," crown=",metrics.crown)

func footprint(label:String)->Dictionary:
	var vp:=SubViewport.new();vp.size=Vector2i(480,270);vp.world_3d=eye.get_world_3d();vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
	var cam:=Camera3D.new();cam.fov=eye.fov;cam.near=eye.near;cam.far=eye.far;cam.cull_mask=2;vp.add_child(cam);cam.global_transform=eye.global_transform;cam.make_current()
	var shader:=Shader.new();shader.code="shader_type spatial;render_mode unshaded,cull_disabled,fog_disabled;void fragment(){ALBEDO=vec3(0,1,0);}"
	var mat:=ShaderMaterial.new();mat.shader=shader
	var originals:Dictionary={}
	for mesh in tower._rig.find_children("*","MeshInstance3D",true,false):
		if mesh.name=="LighthouseBeam":continue
		originals[mesh]=[mesh.material_override,mesh.layers];mesh.material_override=mat;mesh.layers=2
	var result:Dictionary={}
	for kind in ["whole","crown"]:
		if kind=="crown":
			for mesh in originals:
				if not tower._head.is_ancestor_of(mesh):mesh.layers=1
		for i in 3:await process_frame
		await RenderingServer.frame_post_draw
		var frame:=vp.get_texture().get_image()
		var count:=0;var lo:=Vector2i(480,270);var hi:=Vector2i(-1,-1)
		for y in 270:
			for x in 480:
				var c:=frame.get_pixel(x,y)
				if c.g>0.9 and c.r<0.05 and c.b<0.05:count+=1;lo=lo.min(Vector2i(x,y));hi=hi.max(Vector2i(x,y))
		var projected_min:=Vector2(INF,INF);var projected_max:=Vector2(-INF,-INF);var behind:=false
		for mesh in originals:
			if kind=="crown" and not tower._head.is_ancestor_of(mesh):continue
			for vertex in mesh.mesh.get_faces():
				var point:Vector3=mesh.global_transform*vertex
				behind=behind or cam.is_position_behind(point)
				var screen:=cam.unproject_position(point);projected_min=projected_min.min(screen);projected_max=projected_max.max(screen)
		result[kind]={"occupancy":float(count)/(480*270),"pixel_bounds_min":str(lo),"pixel_bounds_max":str(hi),"projected_min":str(projected_min),"projected_max":str(projected_max),"clipped":behind or projected_min.x<0 or projected_min.y<0 or projected_max.x>=480 or projected_max.y>=270}
		frame.save_png(OUT+stage+"/"+label+"-"+kind+".png")
	for mesh in originals:mesh.material_override=originals[mesh][0];mesh.layers=originals[mesh][1]
	vp.queue_free();await process_frame
	return result

