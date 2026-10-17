extends SceneTree
var game: Node
var before: Dictionary
var audio_before := {}
var out := ""
var failures: Array[String]=[]
var completion := {}
var completion_audio := {}
var completion_rng := 0.0
var connected := false
var expected_rng := 0.0
var particles_before := {}
var particles_after := {}
var resumed_pause := {}
var lights_before := {}
var lights_after := {}
func light_snapshot() -> Dictionary:
 var result := {}
 for node in [game._moonlight,game.get_node("ShoreWorld/LighthouseLandmark")._contact_light]:
  result[str(node.name)]={"id":node.get_instance_id(),"transform":str(node.transform),"energy":node.light_energy,"visible":node.visible}
 return result
func particle_snapshot() -> Dictionary:
 var result := {}
 for node in [game.get_node("WeatherDirector")._rain_particles,game.get_node("WeatherDirector")._motes]:
  result[str(node.name)]={"id":node.get_instance_id(),"transform":str(node.transform),"mode":node.process_mode,"seed":node.seed,"fixed":node.use_fixed_seed,"preprocess":node.preprocess,"ratio":node.amount_ratio,"emitting":node.emitting,"speed":node.speed_scale}
 return result
func capture_completion(_success: bool) -> void:
 completion=snap()
 completion_rng=randf()
 particles_after=particle_snapshot()
 lights_after=light_snapshot()
 for path in audio_before:
  var node=game.get_node(path)
  completion_audio[path]={"playing":node.playing,"paused":node.stream_paused,"position":node.get_playback_position(),"playback":node.get_stream_playback().get_instance_id() if node.has_stream_playback() else 0}
func _initialize() -> void: call_deferred("run")
func snap() -> Dictionary:
 var p=game.get_node("Player");var w=game.get_node("WeatherDirector");var lens=game.get_node("LensRain")
 return {"player":str(p.transform),"eye":str(p.get_node("FirstPersonCamera").transform),"velocity":str(p.velocity),"water":[p.camera_waterline,p.camera_water_depth,p.camera_immersion,p.camera_red_region],"game_clock":game._cycle_time,"ocean_clock":game._world.get_node("Ocean")._clock,"weather_clock":w._clock,"impact_clock":w._impact_clock,"weather_rng":w._impact_rng.state,"lens_rng":lens._rng.state,"lens_arrival":lens._arrival,"progression":game._progression._influence,"ritual_age":game.get_node("ShoreRitual").age,"ritual_clock":game.get_node("ShoreRitual")._clock,"audio_clock":game._ambience._clock,"hints":game.get_node("HUDLayer").visible if game.has_node("HUDLayer") else null}
func check(ok: bool, message: String) -> void:
 if not ok:failures.append(message);push_error(message)
func run() -> void:
 out=OS.get_environment("R4B_STARTUP_TEST_OUT");DirAccess.make_dir_recursive_absolute(out)
 node_added.connect(func(node: Node):
  if node.name=="AtmosphereStartup":
   var advance:=int(OS.get_environment("R4B_RNG_ADVANCE"))
   seed(923541)
   for i in advance:randf()
   expected_rng=randf();seed(923541)
   for i in advance:randf()
   node.completed.connect(capture_completion);connected=true)
 game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
 before=snap()
 particles_before=particle_snapshot()
 lights_before=light_snapshot()
 for saved in game._startup_audio:
  resumed_pause[str(game.get_path_to(saved[0]))]=saved[1]
 for node in game.find_children("*","AudioStreamPlayer",true,false)+game.find_children("*","AudioStreamPlayer3D",true,false):
  audio_before[str(game.get_path_to(node))]={"playing":node.playing,"paused":node.stream_paused,"position":node.get_playback_position(),"playback":node.get_stream_playback().get_instance_id() if node.has_stream_playback() else 0}
 check(not game.atmosphere_ready,"not prematurely ready")
 check(game.process_mode==Node.PROCESS_MODE_DISABLED,"gameplay disabled before warmup")

 var started:=Time.get_ticks_msec()
 while not game.atmosphere_ready and Time.get_ticks_msec()-started<31000:
  await process_frame
  if is_instance_valid(game._startup) and not connected:
   game._startup.completed.connect(capture_completion);connected=true
  if is_instance_valid(game._startup) and game._startup.phase in ["render","lighting"]:
   check(snap()==before,"state changed under loading cover")
   if OS.get_environment("R4B_STARTUP_CANCEL")=="1" and (OS.get_environment("R4B_STARTUP_CANCEL_LIGHT")!="1" or game._startup.phase=="lighting"):
    var reason="cancel"
    if OS.get_environment("R4B_STARTUP_ERROR")=="1":
     reason="watchdog";game._startup._started=Time.get_ticks_msec()-31000
     await process_frame
    else: game._quit_cleanly(0)
    check(particles_after==particles_before,"cancel restores production particle instances and settings")
    check(lights_after==lights_before,"cancel restores lighting")
    check(completion_rng==expected_rng,"cancel preserves global RNG")
    FileAccess.open(out+"/cancellation.json",FileAccess.WRITE).store_string(JSON.stringify({"reason":reason,"ready":game.atmosphere_ready,"master_muted":AudioServer.is_bus_mute(0),"report":game.atmosphere_startup_report,"camera_restored":game.get_viewport().get_camera_3d()==game.get_node("Player/FirstPersonCamera"),"cover_removed":game.find_child("AtmosphereLoadingCover",true,false)==null,"particles_restored":particles_after==particles_before,"rng_preserved":completion_rng==expected_rng,"failures":failures},"  "))
    return
 var after:=completion;check(after==before,"startup restores exact observed state")
 check(completion_rng==expected_rng,"startup does not consume global RNG")
 check(particles_after==particles_before,"same production particle instances and settings restored")
 check(lights_after==lights_before,"same production lights and settings restored")
 check(game.atmosphere_ready,"startup reports ready")
 check(not AudioServer.is_bus_mute(0),"master is not muted")
 var audio_after := {}
 for path in audio_before:
  var node=game.get_node(path);var a:Dictionary=audio_before[path]
  audio_after[path]=completion_audio[path]
  check(audio_after[path].playback==a.playback,"same audio playback preserved "+path)
  check(absf(audio_after[path].position-a.position)<0.05,"audio position preserved "+path)
  # is_playing() can be false while stream_paused is true. Test restored pause
  # and advancement of every retained playback, not paused vs resumed booleans.
  check(audio_after[path].paused==resumed_pause[path],"audio pause state restored "+path)
 check(game.get_viewport().get_camera_3d()==game.get_node("Player/FirstPersonCamera"),"gameplay camera current")
 for i in 15:await physics_frame
 for path in audio_before:
  var node=game.get_node(path)
  if DisplayServer.get_name()!="headless" and audio_before[path].playback!=0 and not resumed_pause[path]:
   check(node.playing and not node.stream_paused,"audio continues after startup "+path)
   check(node.get_playback_position()>audio_after[path].position,"audio playback advances "+path)
 FileAccess.open(out+"/state.json",FileAccess.WRITE).store_string(JSON.stringify({"before":before,"after":after,"particles_before":particles_before,"particles_after":particles_after,"lights_before":lights_before,"lights_after":lights_after,"rng_advance":OS.get_environment("R4B_RNG_ADVANCE"),"rng_expected":expected_rng,"rng_actual":completion_rng,"audio_before":audio_before,"audio_after":audio_after,"startup":game.atmosphere_startup_report,"failures":failures},"  "))
 print("R4B_STARTUP_STATE_", "PASS" if failures.is_empty() else "FAIL", " failures=",failures)
 await game._quit_cleanly(0 if failures.is_empty() else 2)
