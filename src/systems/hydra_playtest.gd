extends RefCounted
## Explicit local playtest only. Normal launch retains the entire ritual/route.
static func start(game: Node3D, verify: bool) -> void:
	for i in 30: await game.get_tree().physics_frame
	var ritual=game.get_node("ShoreRitual")
	if not verify:
		# Run the real completion and visible recovery; leave ordinary input live.
		ritual._begin(); ritual.age=18.48
		print("HYDRA_PLAYTEST: remain still after recovery: pressure, violent breakout, failed separation and heavy recovery; ordinary controls remain live.")
		return
	# Packaged runtime proof, explicitly staged, separate from natural-route QA.
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var tower=game.get_node("ShoreWorld/LighthouseLandmark")
	var player=game.get_node("Player")
	var eye=player.get_node("FirstPersonCamera")
	player.position=Vector3(game._world.road_center(75),0.85,75)
	player.rotation.y=PI-2.2; player._camera_pitch=deg_to_rad(70)
	player._update_head_bob(0,0,0); eye.position=Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
	game._qa_daylight=0.12; game._process(0)
	tower.persistent_red=true
	tower.aftermath_motion.begin(711,true); tower.aftermath_motion.begin_growth(tower.hydra_growth_seconds)
	for i in 380: tower.aftermath_motion.advance(0.1)
	tower.update_abyss_watch(0,eye.global_position)
	game.get_node("Ambience")._process(0.1)
	var ok: bool=tower.aftermath_motion.minds.states.size()==2 and tower.aftermath_motion.growth==1.0 and tower.hydra.visible and tower.hydra.members.size()==5
	ok=ok and tower.aftermath_motion.joint_velocity.size()==8 and is_finite(tower.aftermath_motion.breath.x) and tower.aftermath_motion.performance_stage=="living"
	ok=ok and tower.hydra.ATTACH_SECTION==1 and tower.aftermath_motion.JUNCTION_SECTION==1
	ok=ok and game.get_node("Ambience")._interference.sources.size()==2
	ok=ok and tower.aftermath_motion.minds.heads[0]!=tower.aftermath_motion.minds.heads[1]
	for voice in game.get_node("Ambience")._hydra_voices: ok=ok and voice.stream.get_length()>2.0
	for i in 4: await RenderingServer.frame_post_draw
	var image_path := OS.get_environment("SHORE_EXE_CHECK_IMAGE")
	if not image_path.is_empty(): game.get_viewport().get_texture().get_image().save_png(image_path)
	print("EXE_HYDRA_", "PASS" if ok else "FAIL", " runtime=hydra-root-performance junction=",tower.hydra.ATTACH_SECTION," birth_seconds=",tower.hydra_growth_seconds," states=",tower.aftermath_motion.minds.states," optics=",tower.aftermath_motion.minds.optics," growth=",tower.aftermath_motion.growth," breath=",tower.aftermath_motion.breath," inertial_joints=",tower.aftermath_motion.joint_velocity.size()," voices=",game.get_node("Ambience")._hydra_voices.size())
	await game._quit_cleanly(0 if ok else 2)
