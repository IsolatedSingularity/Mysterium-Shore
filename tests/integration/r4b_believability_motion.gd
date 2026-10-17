extends SceneTree
## Movie evidence only. Weather/storage run continuously at 1x from startup.
var game: Node
var player: Node
var eye: Camera3D
var out: String
var rows=[]
var chapters=[]
var start_frame: int
var captures={}
var recording_frame:=0
func _initialize() -> void: run.call_deferred()
func record(chapter: String) -> void:
	var w: Dictionary=game._weather.get_state()
	var pools=game.get_node("WeatherDirector/RainAccumulation")
	var lens=game.get_node("LensRain")
	var beads:=0
	for drop in lens._drops:
		if drop.w>0.05: beads+=1
	w.merge({"lens_beads":beads,"lens_slant":lens.material.get_shader_parameter("drop_slant")})
	w.merge({"chapter":chapter,"movie_frame":Engine.get_process_frames(),"camera":str(eye.global_transform),"player":str(player.position),"pool_level":pools.level,"spill":pools.spill,"inflow_m3_s":pools.inflow,"overflow_m3_s":pools.overflow,"rain_source_db":game._ambience._rain.volume_db,"wind_source_db":game._ambience._wind.volume_db,"rain_playing":game._ambience._rain.playing,"wind_playing":game._ambience._wind.playing,"rain_playback_s":game._ambience._rain.get_playback_position(),"master_peak_db":AudioServer.get_bus_peak_volume_left_db(0,0)})
	w["material_voices"]=[]
	for surface in game._ambience._weather_contacts.voices:
		var voice: AudioStreamPlayer3D=game._ambience._weather_contacts.voices[surface]
		w["material_voices"].append({"surface":surface,"db":voice.volume_db,"position":str(voice.global_position),"playing":voice.playing,"bus":voice.bus})
	w["siren"]=game._ambience.get_audio_telemetry()
	rows.append(w)
func chapter(name_value: String) -> void:
	chapters.append({"name":name_value,"frame":Engine.get_process_frames(),"clock":game._weather._clock})
	print("R4B_GROUNDED_MOTION ",name_value," frame=",Engine.get_process_frames())
func hold(name_value: String,seconds: float) -> void:
	chapter(name_value)
	for i in int(seconds*30):
		await RenderingServer.frame_post_draw
		if i%30==0: record(name_value)
		if i==int(seconds*30)-1: root.get_texture().get_image().save_png(out+"/"+name_value+".png")
func frame_at(position: Vector3,target: Vector3) -> void:
	player.set_physics_process(false)
	game._frame_target(position,target);player._camera_pitch=eye.rotation.x
	player.velocity=Vector3.ZERO;player.reset_physics_interpolation()
func run() -> void:
	out=OS.get_environment("R4B_GROUNDED_MEDIA_OUT");DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while game.get("atmosphere_ready")==false: await process_frame
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera")
	player._automated_input=true
	start_frame=Engine.get_process_frames()
	recording_frame=start_frame
	for label in ["Master","Rain","Wind","Shore","RainContacts","Maritime"]:
		var recorder:=AudioEffectRecord.new();recorder.format=AudioStreamWAV.FORMAT_16_BITS
		AudioServer.add_bus_effect(AudioServer.get_bus_index(label),recorder)
		recorder.set_recording_active(true);captures[label]=recorder
	await hold("opening-natural",6.0)
	Input.action_press("move_forward")
	await hold("road-material-walk",3.0)
	Input.action_release("move_forward")
	frame_at(Vector3(-20,0.4,28),Vector3(-90,4,65))
	await hold("coast-natural-building",86.0)
	frame_at(Vector3(game._world.road_center(-31)-0.8,0.85,-31),Vector3(game._world.road_center(-20)-0.8,0.9,-20))
	await hold("ground-contact-squall",5.0)
	player.set_physics_process(true)
	Input.action_press("move_forward")
	await hold("road-squall-input-walk",3.0)
	Input.action_release("move_forward")
	frame_at(Vector3(game._world.road_center(114)-3.8,0.85,114),Vector3(game._world.road_center(119)-3.8,-0.1,119))
	player.set_physics_process(true)
	Input.action_press("move_forward")
	await hold("gravel-shoulder-input-walk",2.0)
	Input.action_release("move_forward")
	frame_at(Vector3(-12,-1.67648,28),Vector3(-18,-3.6,34))
	await hold("beach-standing-natural",8.0)
	player.set_physics_process(true);Input.action_press("move_right")
	await hold("beach-walk-natural",3.0);Input.action_release("move_right")
	frame_at(Vector3(game._world.road_center(-14)+0.2,0.85,-14),Vector3(game._world.road_center(-14)-2.75,1.0,-14))
	await hold("car-rain-natural",8.0)
	var steps=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	frame_at(steps.route[2]+Vector3.UP*0.85,steps.route[3]-Vector3.UP*0.4)
	await hold("timber-squall-natural",8.0)
	frame_at(Vector3(-20,0.4,28),Vector3(-28,-3.72,29))
	await hold("sea-impact-squall",8.0)
	frame_at(Vector3(game._world.road_center(110)-3.4,0.85,110),Vector3(20,4,110))
	await hold("windward-screen-rain",8.0)
	frame_at(Vector3(-12.30245,-0.12,125),Vector3(-12.30245,-1.10,122))
	await hold("drainage-natural",6.0)
	player.set_physics_process(true);player._camera_pitch=-0.65
	Input.action_press("move_forward")
	await hold("drainage-input-walk",1.0)
	Input.action_release("move_forward")
	await hold("drainage-walking-distance",5.0)
	frame_at(Vector3(game._world.road_center(116)-3.4,0.85,116),Vector3(game._world.road_center(118)-9,-0.9,118))
	await hold("wet-metal-natural",8.0)
	frame_at(Vector3(-20,0.4,28),Vector3(-90,4,65))
	await hold("coast-natural-easing",20.0)
	await hold("storm-to-lull-continuous-1x",25.0)
	await hold("coast-natural-lull",20.0)
	var route=game.get_node("ShoreWorld/Abyss/DescentRoute").route_points
	frame_at(route[72]+Vector3.UP*0.85,route[77]+Vector3.UP)
	player.set_physics_process(true)
	chapter("continuous-shelter-crossing")
	Input.action_press("move_forward")
	var last_record:=0
	var failures=[]
	for index in range(73,112):
		var arrived:=false
		for i in 240:
			var direction:=Vector2(route[index].x-player.position.x,route[index].z-player.position.z)
			if direction.length()<0.24: arrived=true;break
			player.rotation.y=atan2(-direction.x,-direction.y)
			player._camera_pitch=-0.12
			await physics_frame
			if Engine.get_process_frames()-last_record>=15:
				record("continuous-shelter-crossing");last_record=Engine.get_process_frames()
		if not arrived: failures.append({"index":index,"position":str(player.position)});break
	Input.action_release("move_forward")
	await hold("sheltered-natural",6.0)
	var trail=game.get_node("ShoreWorld/Terrain/HillMaintenanceSteps")
	frame_at(trail.route[2]+Vector3.UP*0.85,trail.route[3]+Vector3.UP*2)
	await hold("forest-wind-natural",8.0)
	frame_at(trail.route[2]+Vector3.UP*0.85,trail.route[3]-Vector3.UP*0.4)
	await hold("timber-rock-natural",6.0)
	frame_at(Vector3(-30,-6.0,28),Vector3(-40,-6,30))
	player.set_physics_process(true)
	await hold("submerged-natural",5.0)
	for label in captures:
		captures[label].set_recording_active(false)
		captures[label].get_recording().save_to_wav(out+"/"+label+".wav")
	FileAccess.open(out+"/material-events.json",FileAccess.WRITE).store_string(JSON.stringify(game._ambience._weather_contacts.events,"  "))
	FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"recording_start_frame":recording_frame,"engine":Engine.get_version_info(),"audio_driver":AudioServer.get_driver_name(),"audio_device":AudioServer.output_device,"audio_mix_rate":AudioServer.get_mix_rate(),"raster":str(root.content_scale_size),"fov":eye.fov,"first_frame":start_frame,"chapters":chapters,"samples":rows,"route_failures":failures,"limits":"MovieWriter fixed 30 fps, actual game mix. Weather, wetness and storage advance continuously at 1x; no clock or film staging. Explicit location cuts between chapters. Only shelter-crossing is continuous along its full threshold; ordinary controller inputs. No performance or subjective listening claim."},"  "))
	await game._quit_cleanly(0 if failures.is_empty() else 2)
