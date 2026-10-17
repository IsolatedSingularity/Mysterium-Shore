extends SceneTree
## Read-only observation of the shipped content; no gain or weather overrides.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var out := OS.get_environment("R4B_AUDIO_AUDIT_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	var captures={}
	for label in ["Master","Rain","Wind","Shore","Maritime","Environment"]:
		var bus:=AudioServer.get_bus_index(label)
		var recorder:=AudioEffectRecord.new()
		recorder.format=AudioStreamWAV.FORMAT_16_BITS
		AudioServer.add_bus_effect(bus,recorder)
		recorder.set_recording_active(true)
		captures[label]=recorder
	var rows=[]
	var start:=Time.get_ticks_msec()
	var next_sample:=start
	while Time.get_ticks_msec()-start<30000:
		await RenderingServer.frame_post_draw
		if Time.get_ticks_msec()<next_sample: continue
		next_sample+=1000
		var voices=[]
		for node in game.find_children("*","AudioStreamPlayer",true,false)+game.find_children("*","AudioStreamPlayer3D",true,false):
			if node.stream==null:continue
			var row={"name":str(node.get_path()),"path":node.stream.resource_path,"length":node.stream.get_length(),"playing":node.playing,"paused":node.stream_paused,"gain":node.volume_db,"bus":node.bus,"playhead":node.get_playback_position()}
			if node is AudioStreamPlayer3D:
				row.merge({"position":str(node.global_position),"unit_size":node.unit_size,"max_distance":node.max_distance,"max_db":node.max_db,"cutoff":node.attenuation_filter_cutoff_hz})
			voices.append(row)
		var buses=[]
		for bus in AudioServer.bus_count:
			var effects=[]
			for j in AudioServer.get_bus_effect_count(bus): effects.append(AudioServer.get_bus_effect(bus,j).get_class())
			buses.append({"name":AudioServer.get_bus_name(bus),"send":AudioServer.get_bus_send(bus),"gain":AudioServer.get_bus_volume_db(bus),"mute":AudioServer.is_bus_mute(bus),"peak_db":AudioServer.get_bus_peak_volume_left_db(bus,0),"effects":effects})
		rows.append({"frame":Engine.get_process_frames(),"weather":game._weather.get_state(),"position":str(game._player.position),"voices":voices,"buses":buses})
	for label in captures:
		captures[label].set_recording_active(false)
		captures[label].get_recording().save_to_wav(out+"/"+label+".wav")
	FileAccess.open(out+"/audit.json",FileAccess.WRITE).store_string(JSON.stringify({"identity":FileAccess.get_file_as_string("res://build_identity.json") if FileAccess.file_exists("res://build_identity.json") else "source","engine":Engine.get_version_info(),"driver":AudioServer.get_driver_name(),"device":AudioServer.output_device,"samples":rows,"limits":"Actual output, no subjective listening. Master is post-effects; diagnostic child buses precede Environment/master filtering."},"  "))
	await game._quit_cleanly(0)
