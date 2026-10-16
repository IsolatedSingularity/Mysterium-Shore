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
func capture_completion(_success: bool) -> void:
 completion=snap()
 completion_rng=randf()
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
   seed(923541);expected_rng=randf();seed(923541)
   node.completed.connect(capture_completion);connected=true)
 game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
 before=snap()
 for node in game.find_children("*","AudioStreamPlayer",true,false)+game.find_children("*","AudioStreamPlayer3D",true,false):
  audio_before[str(game.get_path_to(node))]={"playing":node.playing,"paused":node.stream_paused,"position":node.get_playback_position(),"playback":node.get_stream_playback().get_instance_id() if node.has_stream_playback() else 0}
 check(not game.atmosphere_ready,"not prematurely ready")
 check(game.process_mode==Node.PROCESS_MODE_DISABLED,"gameplay disabled before warmup")

 var started:=Time.get_ticks_msec()
 while not game.atmosphere_ready and Time.get_ticks_msec()-started<31000:
  await process_frame
  if is_instance_valid(game._startup) and not connected:
   game._startup.completed.connect(capture_completion);connected=true
  if is_instance_valid(game._startup) and game._startup.phase=="render":
   check(snap()==before,"state changed under loading cover")
   if OS.get_environment("R4B_STARTUP_CANCEL")=="1":
    var reason="cancel"
    if OS.get_environment("R4B_STARTUP_ERROR")=="1":
     reason="watchdog";game._startup._started=Time.get_ticks_msec()-31000
     await process_frame
    else: game._quit_cleanly(0)
    FileAccess.open(out+"/cancellation.json",FileAccess.WRITE).store_string(JSON.stringify({"reason":reason,"ready":game.atmosphere_ready,"master_muted":AudioServer.is_bus_mute(0),"report":game.atmosphere_startup_report,"camera_restored":game.get_viewport().get_camera_3d()==game.get_node("Player/FirstPersonCamera"),"cover_removed":game.find_child("AtmosphereLoadingCover",true,false)==null},"  "))
    return
 var after:=completion;check(after==before,"startup restores exact observed state")
 check(completion_rng==expected_rng,"startup does not consume global RNG")
 check(game.atmosphere_ready,"startup reports ready")
 check(not AudioServer.is_bus_mute(0),"master is not muted")
 var audio_after := {}
 for path in audio_before:
  var node=game.get_node(path);var a:Dictionary=audio_before[path]
  audio_after[path]=completion_audio[path]
  check(audio_after[path].playback==a.playback,"same audio playback preserved "+path)
  check(absf(audio_after[path].position-a.position)<0.05,"audio position preserved "+path)
 check(game.get_viewport().get_camera_3d()==game.get_node("Player/FirstPersonCamera"),"gameplay camera current")
 FileAccess.open(out+"/state.json",FileAccess.WRITE).store_string(JSON.stringify({"before":before,"after":after,"audio_before":audio_before,"audio_after":audio_after,"startup":game.atmosphere_startup_report,"failures":failures},"  "))
 print("R4B_STARTUP_STATE_", "PASS" if failures.is_empty() else "FAIL", " failures=",failures)
 await game._quit_cleanly(0 if failures.is_empty() else 2)
