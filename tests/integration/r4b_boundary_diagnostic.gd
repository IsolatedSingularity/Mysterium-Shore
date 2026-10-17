extends SceneTree
## Temporary visibility diagnostics only. Never a production quality preset.
var game: Node
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var out := OS.get_environment("R4B_BOUNDARY_OUT")
	if out.is_empty(): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	for i in 20: await process_frame
	# Freeze the live startup camera and all gameplay state, not a reframed view.
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var eye: Camera3D=game.get_node("Player/FirstPersonCamera")
	var fog=game.find_child("CoastalFogVolume",true,false)
	var ocean=game.get_node("ShoreWorld/Ocean")
	var lighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	var lower=lighthouse.get_node("ColossalLighthouseTower/LowerMasonry")
	var beam=lighthouse.find_child("LighthouseBeam",true,false)
	var reef=lighthouse.get_node("LighthouseReef")
	var original={"fog":fog.visible,"ocean":ocean.visible,"lighthouse":lighthouse.visible,"lower":lower.visible,"beam":beam.visible,"reef":reef.visible}
	var records=[]
	for mode in ["baseline","fog-off","ocean-off","lighthouse-off","beam-off","reef-off","lower-masonry-off","fog-and-lower-off","fog-and-lighthouse-off","restored"]:
		fog.visible=original.fog and mode not in ["fog-off","fog-and-lighthouse-off","fog-and-lower-off"]
		ocean.visible=original.ocean and mode!="ocean-off"
		lighthouse.visible=original.lighthouse and mode not in ["lighthouse-off","fog-and-lighthouse-off"]
		lower.visible=original.lower and mode not in ["lower-masonry-off","fog-and-lower-off"]
		beam.visible=original.beam and mode!="beam-off"
		reef.visible=original.reef and mode!="reef-off"
		for i in 4: await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(out+"/"+mode+".png")
		records.append({"mode":mode,"camera":str(eye.global_transform),"fov":eye.fov,"near":eye.near,"far":eye.far,"weather":game._weather.get_state(),"daylight":game._qa_daylight,"cycle_time":game._cycle_time})
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"engine":Engine.get_version_info(),"raster":str(root.content_scale_size),"original_visibility":original,"lower_masonry_transform":str(lower.global_transform),"lower_masonry_aabb":str(lower.get_aabb()),"landmark_position":str(lighthouse.landmark_position),"apparent_scale":lighthouse.apparent_scale,"render_scale":lighthouse.render_scale,"records":records,"limits":"Same frozen live startup camera and gameplay state. GPU particles and shader TIME are not frozen; baseline/restored repetition exposes temporal variation. Visibility removal is diagnosis only."},"  "))
	game.process_mode=Node.PROCESS_MODE_INHERIT
	await game._quit_cleanly(0)
