extends SceneTree
## Reproducible stationary Compatibility probe; --diagnose isolates shader/depth/pose.
const OUT := "res://artifacts/qa/r1-revision/"
var game: Node3D
var records: Array = []
var label := "baseline"
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--label="): label=arg.trim_prefix("--label=")
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var tower := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	var player := game.get_node("Player") as ShorePlayer
	var eye := player.get_node("FirstPersonCamera") as Camera3D
	# Same actual spawn position, looking toward the landmark, no translation.
	for i in 900: await process_frame
	var spawn := player.position
	game._frame_target(spawn, tower.get_landmark_target())
	if game.has_node("HUDLayer/ControlHint"): game.get_node("HUDLayer/ControlHint").hide()
	for i in 30: await process_frame
	var camera_pose := eye.global_transform
	await capture("stationary-game", root, 96)
	if "--diagnose" in OS.get_cmdline_user_args():
		game._qa_daylight=0.12
		await capture("night-live", root,48)
		game.get_node("PostProcessLayer").visible=false
		await capture("night-no-post",root,48)
		game.get_node("WeatherDirector").visible=false
		eye.get_node("CoastalFogVolume").visible=false
		await capture("night-no-weather-post",root,48)

		game.process_mode=Node.PROCESS_MODE_DISABLED
		game.visible=false
		var vp:=SubViewport.new();vp.size=Vector2i(480,270);vp.own_world_3d=true;vp.msaa_3d=Viewport.MSAA_2X;vp.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(vp)
		var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("102028");vp.add_child(env)
		var cam:=Camera3D.new();cam.fov=69;cam.near=0.16;cam.far=240000;vp.add_child(cam);cam.global_transform=camera_pose;cam.make_current()
		var rig:=ShoreLighthouse.new();vp.add_child(rig);rig.build();rig.set_process(false);rig.update_abyss_watch(0,cam.position)
		rig._beacon_pivot.visible=false;rig._contact_light.visible=false
		var originals: Dictionary={}
		for mesh in rig._rig.find_children("*","MeshInstance3D",true,false):
			if mesh.name != "LighthouseBeam" and mesh.material_override is ShaderMaterial: originals[mesh]=mesh.material_override
		for mode in ["isolated-live","time-frozen","near-10","sockets-hidden","masonry-only","flat","detail-only","subpixel-motion","subpixel-flat","subpixel-no-detail","subpixel-near-10"]:
			cam.global_transform=camera_pose
			cam.near=10 if mode in ["near-10","subpixel-near-10"] else 0.16
			for mesh in originals:
				mesh.visible=mesh.name!="LighthouseBeam"
				if mode=="sockets-hidden" and "Socket" in String(mesh.name): mesh.visible=false
				if mode=="masonry-only":mesh.visible=mesh.name=="SpineSection3"
				var original: ShaderMaterial=originals[mesh]
				var mat:=original.duplicate() as ShaderMaterial
				var source: String=original.shader.code
				if mode in ["time-frozen","near-10","sockets-hidden","masonry-only","flat","subpixel-motion","subpixel-flat","subpixel-no-detail","subpixel-near-10"]: source=source.replace("TIME","0.0")
				if mode in ["flat","subpixel-flat"]: source=source.substr(0,source.find("void fragment()"))+"void fragment(){ALBEDO=base_color;}"
				if mode=="detail-only":source=source.replace("TIME","0.0").replace("veil * 0.035","0.0")
				if mode=="subpixel-no-detail": source=source.replace("mortar*0.16 + runoff*0.22", "0.0").replace("veil * 0.035", "0.0")
				var shader:=Shader.new();shader.code=source;mat.shader=shader;mesh.material_override=mat
			await capture(mode,vp,48,cam if mode.begins_with("subpixel-") else null)
		vp.queue_free();await process_frame
	var f:=FileAccess.open(OUT+label+"-temporal.json",FileAccess.WRITE);f.store_string(JSON.stringify(records,"  "));f.close()
	print("LIGHTHOUSE_TEMPORAL_CAPTURE_PASS ", label)
	game.process_mode=Node.PROCESS_MODE_INHERIT
	await game._quit_cleanly(0)
func capture(mode:String, viewport:Viewport,count:int,cam:Camera3D=null)->void:
	var folder:=OUT+label+"-"+mode
	DirAccess.make_dir_recursive_absolute(folder)
	var base:=cam.global_transform if cam!=null else Transform3D.IDENTITY
	for i in 4:await process_frame
	for frame in count:
		if cam!=null:
			cam.global_transform=base
			cam.rotate_y(sin(float(frame)/count*TAU)*0.0005)
		for tick in 2:await process_frame
		await RenderingServer.frame_post_draw
		viewport.get_texture().get_image().save_png(folder+"/%03d.png"%frame)
		records.append({"case":mode,"frame":frame,"camera":str(cam.global_transform) if cam!=null else "fixed","time_usec":Time.get_ticks_usec()})
	print("TEMPORAL_CASE ", mode)
