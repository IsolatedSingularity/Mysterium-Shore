extends SceneTree
var failed := false
func _initialize() -> void:
	# Real-time mixer acceptance: yield CPU between frames, never fixed FPS.
	Engine.max_fps=60
	call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed=true
		push_error("AUDIO_MIX_FAIL "+message)
func context(player: ShorePlayer,game: Node,id: String) -> void:
	player.is_in_water=id in ["ocean","red_sea"]
	player.is_in_red_water=id=="red_sea"
	player.position={"ocean":Vector3(-36,-3.7,30),"watch":Vector3(0,0.84,139),"stairs":Vector3(60,-50,196),"red_sea":Vector3(0,-114.6,196)}[id]
	game.get_node("ChasmProgression").force_influence_for_qa(1.0 if id!="ocean" else 0.0)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	var score := game.get_node("Ambience/ContextScore")
	var recorders: Array[AudioEffectRecord]=[]
	var buses := [0,AudioServer.get_bus_index("Score"),AudioServer.get_bus_index("Environment")]
	var slots: Array[int]=[]
	for bus in buses:
		var recorder := AudioEffectRecord.new()
		recorder.format=AudioStreamWAV.FORMAT_16_BITS
		slots.append(AudioServer.get_bus_effect_count(bus))
		AudioServer.add_bus_effect(bus,recorder)
		recorders.append(recorder)
	# WASAPI supplies the real clock; silence the device after the Master capture.
	var silence := AudioEffectAmplify.new()
	silence.volume_db=-80.0
	AudioServer.add_bus_effect(0,silence)
	# Adding an effect rebuilds bus instances; activate only after setup is final.
	for recorder in recorders: recorder.set_recording_active(true)
	# Interrupt each piece and later return until its real mixer EOF.
	for id in ["ocean","watch","stairs","red_sea"]:
		context(player,game,id)
		await create_timer(12.0).timeout
	for id in ["ocean","watch","stairs","red_sea"]:
		context(player,game,id)
		var finished := false
		for second in 55:
			await create_timer(1.0).timeout
			for event in score.events:
				if event.event=="finish" and event.context==id: finished=true
			if finished: break
		check(finished,"source never reached natural EOF: "+id)
	# The response has its own space after the score tail, captured through Master.
	game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin").awaken()
	await create_timer(ShoreExperience.RITUAL_SECONDS+5.0).timeout
	for recorder in recorders: recorder.set_recording_active(false)
	var labels := ["coastal-mix","score-isolated","environment-isolated"]
	for i in 3:
		var recording := recorders[i].get_recording()
		check(recording!=null and recording.get_length()>150.0,"missing recording")
		if recording!=null:
			var maximum := 0.0
			var pcm := recording.data
			for index in range(0,pcm.size(),2): maximum=maxf(maximum,absf(float(pcm.decode_s16(index))/32768.0))
			check(maximum>0.001 and maximum<(0.892 if i==0 else 0.999),"silent/clipped "+labels[i])
			check(recording.save_to_wav("res://artifacts/qa/"+labels[i]+".wav")==OK,"save failed")
			print("AUDIO_RECORD ",labels[i]," seconds=",recording.get_length()," peak_db=",linear_to_db(maximum))
		AudioServer.remove_bus_effect(buses[i],slots[i])
	var report := FileAccess.open("res://artifacts/qa/score-events.json",FileAccess.WRITE)
	report.store_string(JSON.stringify({"events":score.events},"  "))
	print("AUDIO_MIX_","FAIL" if failed else "PASS"," full_tails=4 resumes=4 response=42s")
	await game._quit_cleanly(2 if failed else 0)
