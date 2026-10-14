extends SceneTree
## Short natural coast performance, unity analysis buses only. No actor posing.
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var out := OS.get_environment("SHORE_HYDRA_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out); seed(711)
	var game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	for i in 30: await physics_frame
	var ambience=game.get_node("Ambience")
	var tower=game.get_node("ShoreWorld/LighthouseLandmark"); tower.aftermath_seed=1907
	var player=game.get_node("Player"); var ritual=game.get_node("ShoreRitual")
	for name in ["VocalAnalysis","StructureAnalysis"]:
		AudioServer.add_bus(); var bus := AudioServer.bus_count-1
		AudioServer.set_bus_name(bus,name); AudioServer.set_bus_send(bus,"Hollow")
	for source in ambience._hydra_voices: source.bus="VocalAnalysis"
	for source in [ambience._aftermath_hum,ambience._aftermath_stress]: source.bus="StructureAnalysis"
	var records := {}
	for name in ["VocalAnalysis","StructureAnalysis","Rain","Wind","Master"]:
		var recorder := AudioEffectRecord.new(); recorder.format=AudioStreamWAV.FORMAT_16_BITS
		AudioServer.add_bus_effect(AudioServer.get_bus_index(name),recorder)
		recorder.set_recording_active(true); records[name]=recorder
	var mute := AudioEffectAmplify.new(); mute.volume_db=-80
	AudioServer.add_bus_effect(0,mute)
	var start := Time.get_ticks_usec(); var placed := false; var trace := []
	ritual._begin(); ritual.age=18.48
	while float(Time.get_ticks_usec()-start)/1000000.0<48:
		await physics_frame
		if ritual._hydra_recovered and not game._is_respawning:
			if not placed:
				player.position=Vector3(-20,1,28); player.velocity=Vector3.ZERO; placed=true
			player.rotation.y=1.35; player._camera_pitch=deg_to_rad(68)
		trace.append({"elapsed":float(Time.get_ticks_usec()-start)/1000000.0,"stage":tower.aftermath_motion.performance_stage,"vocals":ambience._vocals.telemetry()})
	var missing := []
	for name in records:
		records[name].set_recording_active(false)
		var recording=records[name].get_recording()
		if recording==null: missing.append(name)
		else: recording.save_to_wav(out+"/"+name+".wav")
	var file=FileAccess.open(out+"/trace.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"source":OS.get_environment("SHORE_HYDRA_SOURCE"),"seed":1907,"frames":trace,"scope":"Natural coast, staged final ritual tick. Unity stem sub-buses send to unchanged Hollow. Master protection unchanged. Stems are before common Environment gain/filter."})); file.close()
	print("AUDIO_BALANCE_","CAPTURED" if missing.is_empty() else "INCOMPLETE", " missing=",missing)
	await game._quit_cleanly(0 if missing.is_empty() else 2)
