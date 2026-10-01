extends SceneTree
## Real-renderer socket depth comparison at the ordinary spawn position.
const OUT:="res://artifacts/qa/r1-extreme/ring-final/"
func _initialize()->void:call_deferred("run")
func run()->void:
	if DisplayServer.get_name()=="headless":quit(2);return
	var world:=Node3D.new();root.add_child(world)
	var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("182a30");world.add_child(env)
	var eye:=Camera3D.new();eye.fov=69;eye.near=0.16;eye.far=240000;world.add_child(eye);eye.position=Vector3(-5.440029,1.72,-31);eye.make_current()
	var rig:Node3D=ShoreLighthouse.new();world.add_child(rig);rig.build();rig.set_process(false);rig.update_abyss_watch(0,eye.position);rig._beacon_pivot.visible=false;rig._contact_light.visible=false
	for mat in rig._monolith_materials:
		var shader:=Shader.new();shader.code=FileAccess.get_file_as_string("res://shaders/environment/lighthouse_monolith.gdshader").replace("TIME","0.0");mat.shader=shader
	var camera_poses:Array[Transform3D]=[]
	for h in [rig.foundation_height*rig.apparent_scale,(rig.foundation_height+4*rig.spine_length)*rig.apparent_scale]:
		eye.look_at(eye.position+(Vector3(rig.landmark_position.x,h+rig.landmark_position.y,rig.landmark_position.z)-eye.position)*rig.render_scale,Vector3.UP)
		camera_poses.append(eye.transform)
	for mode in ["original","near10","sockets-hidden"]:
		eye.near=10.0 if mode=="near10" else 0.16
		for socket in rig._rig.find_children("*Socket*","MeshInstance3D",true,false):socket.visible=mode!="sockets-hidden"
		for joint in 2:
			var dir:String=OUT+mode+"-joint%d"%joint;DirAccess.make_dir_recursive_absolute(dir)
			for frame in 96:
				eye.transform=camera_poses[joint]
				eye.rotate_object_local(Vector3.RIGHT,sin(float(frame)/96*TAU)*0.004)
				for i in 2:await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(dir+"/%03d.png"%frame)
	print("RING_DIAGNOSIS_CAPTURE_PASS")
	world.queue_free();await process_frame;ShoreResourceCatalog.clear_for_tests();quit()


