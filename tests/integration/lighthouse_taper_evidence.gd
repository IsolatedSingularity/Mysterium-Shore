extends SceneTree
## One finite Compatibility session: matching baseline/candidate views and onset clip.
var ROOT := "res://artifacts/qa/r1-taper/"
var out := ROOT+"probe01/"
var game: Node3D
var current: ShoreLighthouse
var baseline: Node3D
var eye: Camera3D
var records: Array = []
var failed := false
func _initialize() -> void: call_deferred("run")

func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	if "--revision" in OS.get_cmdline_user_args(): ROOT="res://artifacts/qa/r1-taper-revision/"
	if "--silhouette" in OS.get_cmdline_user_args(): ROOT="res://artifacts/qa/r1-heavy-taper/"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--run="): out=ROOT+arg.trim_prefix("--run=")+"/"
	if DirAccess.dir_exists_absolute(out):
		push_error("Evidence directory exists; refusing overwrite"); quit(2); return
	DirAccess.make_dir_recursive_absolute(out+"motion")
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	current=game.get_node("ShoreWorld/LighthouseLandmark")
	current.set_process(false)
	eye=game.get_node("Player/FirstPersonCamera")
	baseline=load(ROOT+"history/baseline_lighthouse.gd").new()
	game.add_child(baseline); baseline.build(); baseline.set_process(false); baseline.hide()
	# Fixed warmup followed by frozen native shader TIME and all ambient owners.
	# Only declared progression/ritual samples advance below; no altered shader.
	for i in 30: await process_frame
	Engine.time_scale=0.0
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var weather:=game.get_node("WeatherDirector")
	var views: Array=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"views.json"))
	for view in views:
		apply_view(view)
		await pair(view.name,"still")
	apply_view(views[1])
	await pair("repeat-rest","repeat")
	# Diagnostic ablation only; production sockets and all final views stay intact.
	if "--probe" in OS.get_cmdline_user_args():
		for i in [0,1]: baseline._spine[i].get_node("SpineSocket%d"%i).hide()
		await pair("sockets-hidden-rest","diagnostic")
		for i in [0,1]: baseline._spine[i].get_node("SpineSocket%d"%i).show()
	# Exercise actual game reset ownership without a full ritual journey.
	current.persistent_red=false
	game._debug_respawn()
	if current.acquisition!=0 or current._spine_angles[-1]!=0 or current.persistent_red: failed=true
	current.persistent_red=true; game.get_node("ShoreRitual").completed=true
	game._debug_respawn(); current._process(0)
	if not current.persistent_red or not current._aftermath.revealed: failed=true
	var manifest := {"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),
		"driver":RenderingServer.get_current_rendering_driver_name(),"gpu":RenderingServer.get_video_adapter_name(),
		"physics":game.get_world_3d().direct_space_state.get_class(),"source":JSON.parse_string(FileAccess.get_file_as_string(ROOT+"source.json")),
		"human_approved":false,"seed":711,"warmup_frames":30,"engine_time_scale_after_warmup":0.0,
		"weather_clock":weather._clock,"ocean_clock":game.get_node("ShoreWorld/Ocean")._clock,
		"daylight_override":0.12,"clock_policy":"30 fixed-fps warmup frames, then frozen shader TIME and ambient owners; explicit production state samples",
		"motion_policy":"Fixed rest and early-acquisition gameplay samples; no timing change or live walking claim",
		"game_reset_checks_pass":not failed,"frames":records}
	var file:=FileAccess.open(out+"manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(manifest,"  ")); file.close()
	print("TAPER_EVIDENCE_", "FAIL" if failed else "PASS", " frames=",records.size())
	Engine.time_scale=1.0
	await game._quit_cleanly(2 if failed else 0)

func vector(values: Array, offset: int=0) -> Vector3:
	return Vector3(values[offset],values[offset+1],values[offset+2])

func apply_view(view: Dictionary) -> void:
	var player:=game.get_node("Player") as Node3D
	player.rotation=Vector3.ZERO
	player.position=vector(view.player)
	var camera_values: Array=view.camera
	var transform:=Transform3D(Basis(vector(camera_values),vector(camera_values,3),vector(camera_values,6)),vector(camera_values,9))
	if view.has("road_z"):
		player.position=Vector3(game.get_node("ShoreWorld").road_center(view.road_z),1,view.road_z)
		transform.origin=player.position+Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
		view.influence=ShoreChasmProgression.influence_for_z(view.road_z)
	if view.has("pitch_degrees"):
		# Free-look fixture fixed before any production edit, with unchanged gameplay FOV.
		var forward := -transform.basis.z
		forward.y=0; forward=forward.normalized()
		var pitch: float=deg_to_rad(view.pitch_degrees)
		transform.basis=Basis.looking_at(forward*cos(pitch)+Vector3.UP*sin(pitch),Vector3.UP)
	eye.global_transform=transform
	var ritual:=game.get_node("ShoreRitual")
	ritual.reset_effects()
	if view.ritual_age>=0: ritual._begin(); ritual._physics_process(view.ritual_age)
	game.get_node("ChasmProgression").force_influence_for_qa(view.influence)
	eye.fov=view.fov; eye.near=view.near
	baseline.finale_pressure=current.finale_pressure
	refresh_environment()

func refresh_environment() -> void:
	game._process(0)
	game.get_node("WeatherDirector")._process(0)
	game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")._physics_process(0)

func pair(label: String, kind: String, frame: int=-1) -> void:
	var influence: float=game.get_node("ChasmProgression").get_influence()
	for variant in ["before","after"]:
		var rig: Node3D=baseline if variant=="before" else current
		current.visible=variant=="after"; baseline.visible=variant=="before"
		rig.update_abyss_watch(influence,eye.global_position); rig._process(0)
		for i in 4: await process_frame
		await RenderingServer.frame_post_draw
		var path:=("%s-%s.png"%[variant,label]) if frame<0 else ("motion/%s-%03d.png"%[variant,frame])
		var image:=root.get_texture().get_image()
		if image.get_size()!=Vector2i(480,270) or image.save_png(out+path)!=OK: failed=true
		var t:=eye.global_transform
		var row: Dictionary={"file":path,"kind":kind,"view":label,"variant":variant,"frame":frame,
			"camera":[t.basis.x.x,t.basis.x.y,t.basis.x.z,t.basis.y.x,t.basis.y.y,t.basis.y.z,t.basis.z.x,t.basis.z.y,t.basis.z.z,t.origin.x,t.origin.y,t.origin.z],
			"fov":eye.fov,"near":eye.near,"far":eye.far,"influence":influence,"acquisition":rig.acquisition,
			"pressure":rig.finale_pressure,"ritual_age":game.get_node("ShoreRitual").age,"flood_rise":ShoreRedSeaState.rise,
			"spine_angles":str(rig._spine_angles),"head":str(rig._head_pose),"optical":str(rig._watch_origin.global_position),
			"landmark_position":str(rig.landmark_position),"apparent_scale":rig.apparent_scale,"render_scale":rig.render_scale}
		var projected: Array=[]
		for h in [rig.foundation_height,rig.foundation_height+rig.spine_length]:
			var ring: Array=[]
			var radius: float=rig._body_radius(0 if h==rig.foundation_height else 1)
			for side in 32:
				var a: float=TAU*side/32.0
				var p: Vector3=rig._rig.global_transform*Vector3(cos(a)*radius,h,sin(a)*radius)
				var screen:=eye.unproject_position(p)
				ring.append([screen.x,screen.y])
			projected.append(ring)
		row["projected_lower_rings"]=projected
		row.merge(rig.attention_metrics()); records.append(row)
	if frame<0 or frame%30==0: print("TAPER_CAPTURE ",label," ",frame)
