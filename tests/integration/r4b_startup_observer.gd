extends Node
## Observer autoload: the engine starts its configured main scene normally.
## MovieWriter is evidence only. Never use these fixed-fps frames as timing data.
var game: Node
var frames := 0
var ready_frame := -1
var observations := []
var out := ""
var ending := false
func _ready() -> void:
 out=OS.get_environment("R4B_STARTUP_MEDIA_OUT")
 DirAccess.make_dir_recursive_absolute(out)
 process_mode=Node.PROCESS_MODE_ALWAYS
 RenderingServer.frame_post_draw.connect(observe)
func observe() -> void:
 if ending:return
 frames+=1
 game=get_tree().current_scene
 if game==null:return
 if game.atmosphere_ready and ready_frame<0:ready_frame=frames
 if ready_frame>=0:
  var elapsed:=frames-ready_frame
  if elapsed==30:Input.action_press("move_forward")
  if elapsed==150:Input.action_release("move_forward")
  if elapsed>=240:
   ending=true
   FileAccess.open(out+"/manifest.json",FileAccess.WRITE).store_string(JSON.stringify({"ready_frame":ready_frame,"samples":observations,"startup":game.atmosphere_startup_report,"limits":"Normal engine main-scene boot with observer autoload and scripted production input. Fixed 30fps MovieWriter mix; not real-time latency or subjective listening evidence."},"  "))
   game._quit_cleanly(0);return
 var cover=game.find_child("AtmosphereLoadingCover",true,false)
 if frames%15==0 or frames==ready_frame:
  var voices={}
  for path in ["Ambience/ForegroundRain","Ambience/CoastalWind","Ambience/ContextScore/Ocean"]:
   var v=game.get_node_or_null(path)
   if v!=null:voices[path]={"playing":v.playing,"paused":v.stream_paused,"position":v.get_playback_position(),"playback":v.get_stream_playback().get_instance_id() if v.has_stream_playback() else 0}
  observations.append({"frame":frames,"ready":game.atmosphere_ready,"cover":cover!=null,"position":str(game._player.position),"voices":voices,"master_muted":AudioServer.is_bus_mute(0)})
 if frames in [15,45,75] or frames==ready_frame or frames==ready_frame+120:
  get_viewport().get_texture().get_image().save_png(out+"/frame-%04d.png"%frames)
