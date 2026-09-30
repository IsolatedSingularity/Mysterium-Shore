extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("_run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed=true
		push_error("HORROR_AUDIO_FAIL "+message)
func _run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	var world := game.get_node("ShoreWorld")
	var abyss := world.get_node("Abyss") as ShoreAbyss
	var ocean := world.get_node("Ocean") as ShoreOcean
	var progression := game.get_node("ChasmProgression")
	progression.set_process(false)
	var ambience := game.get_node("Ambience")
	var exploration := game.get_node("ShoreExploration")
	for i in 20: await physics_frame
	var road_x: float = world.road_center(-40.0)
	for spec in [["asphalt",Vector3(road_x,0.9,-40)],["gravel",Vector3(road_x-8,ShoreGeometry.coast_height(-8,-40)+0.84,-40)],["grass",Vector3(road_x+16,ShoreGeometry.coast_height(16,-40)+0.84,-40)],["metal",abyss.route_point(0.2)+Vector3.UP*0.84]]:
		player.position=spec[1]
		player.velocity=Vector3.ZERO
		for i in 8: await physics_frame
		check(player._surface_steps.choose(player)==spec[0],"wrong contact surface: "+str(spec[0])+" got "+player._surface_steps.choose(player))
	for surface in ["asphalt","gravel","metal","water","grass","wood"]:
		var previous: AudioStream
		for i in 16:
			var next: AudioStream=player._surface_steps.next(surface)
			check(next!=previous,"repeated footstep "+surface)
			previous=next
	var recorder := AudioEffectRecord.new()
	recorder.format=AudioStreamWAV.FORMAT_16_BITS
	var slot := AudioServer.get_bus_effect_count(0)
	AudioServer.add_bus_effect(0,recorder)
	recorder.set_recording_active(true)
	# 60 seconds in real water includes a whole 36-second piece and a repeat gap.
	player.position=Vector3(-36,ocean.surface_height(Vector3(-36,0,30))-0.12,30)
	player.velocity=Vector3.ZERO
	progression.force_influence_for_qa(0.0)
	Input.action_press("swim")
	for second in 84:
		if second==60:
			Input.action_release("swim")
			player.position=abyss.route_point(0.75)+Vector3.UP*0.84
			player.velocity=Vector3.ZERO
			progression.force_influence_for_qa(1.0)
		if second in [64,65,66,67]:
			player._footstep_player.stream=player._surface_steps.next("metal")
			player._footstep_player.bus="ChasmFoley"
			player._footstep_player.volume_db=-16
			player._footstep_player.play()
		if second==70: exploration._pickup.play()
		if second==74:
			exploration._pickup.stream=load("res://assets/audio/maritime/lens_pickup.wav")
			exploration._pickup.play()
		await create_timer(1.0).timeout
		if second>10 and second<59:
			check(game.get_node("Ambience/ContextScore").desired=="ocean" and player.is_in_water,"water context lost at "+str(second))
			check(game.get_node("Ambience/ContextScore").voice.volume_db<=-2.99,"water score exceeds gain cap")
		if second==62: check(game.get_node("Ambience/ContextScore").desired=="stairs","descent context not selected")
	recorder.set_recording_active(false)
	var recording := recorder.get_recording()
	check(recording!=null and recording.get_length()>80,"missing sustained mix")
	if recording!=null: recording.save_to_wav("res://artifacts/qa/sustained-water-chasm-mix.wav")
	AudioServer.remove_bus_effect(0,slot)
	print("HORROR_AUDIO_","FAIL" if failed else "PASS"," water=60s piece=36s surfaces=6 nonrepeat=96")
	await game._quit_cleanly(2 if failed else 0)
