extends SceneTree
## Fixed-view acquisition sweep and independent crown proportion references.
const OUT:="res://artifacts/qa/r1-sixth/motion/"
var records:Array=[]
func _initialize()->void:call_deferred("run")
func run()->void:
 if DisplayServer.get_name()=="headless":quit(2);return
 DirAccess.make_dir_recursive_absolute(OUT)
 var game:Node3D=(load("res://scenes/main.tscn") as PackedScene).instantiate();root.add_child(game)
 game._qa_daylight=0.12
 game.get_node("Player").set_physics_process(false);game.get_node("ChasmProgression").set_process(false);game.get_node("ShoreRitual").set_physics_process(false)
 if game.has_node("HUDLayer/ControlHint"):game.get_node("HUDLayer/ControlHint").hide()
 var rig:=game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
 var eye:=game.get_node("Player/FirstPersonCamera") as Camera3D
 game._frame_target(Vector3(-5,0.85,139),Vector3(0,1,0))
 game.get_node("ChasmProgression").force_influence_for_qa(1.0)
 game._frame_target(Vector3(-5,0.85,139),rig.get_landmark_target())
 var playable:=eye.global_transform
 var playable_fov:=eye.fov
 var base:=rig._rig.global_position
 var scale:=rig.render_scale*rig.apparent_scale
 eye.global_position=base+Vector3(280000,220000,300000)*scale;eye.look_at(base+Vector3.UP*140000*scale,Vector3.UP)
 var oblique:=eye.global_transform
 rig.set_process(false)
 for label in ["acquisition-playable","acquisition-oblique"]:DirAccess.make_dir_recursive_absolute(OUT+label)
 for frame in 120:
  eye.global_transform=playable;eye.fov=playable_fov
  var influence:=lerpf(0.25,1.0,float(frame)/119)
  game.get_node("ChasmProgression").force_influence_for_qa(influence)
  rig._process(1.0/15.0)
  records.append({"frame":frame,"influence":influence,"head_tilt":rig.get_watch_angle_degrees(),"spine_angles":str(rig._spine_angles),"optical":str(rig._watch_origin.global_transform),"gimbal":str(rig._beacon_pivot.global_transform)})
  await save_frame(OUT+"acquisition-playable/%03d.png"%frame)
  eye.global_transform=oblique;eye.fov=55
  await save_frame(OUT+"acquisition-oblique/%03d.png"%frame)
 var f:=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE);f.store_string(JSON.stringify({"sequence":"8-second QA progression sweep, not a player-speed benchmark","playable_camera":str(playable),"playable_fov":playable_fov,"oblique_camera":str(oblique),"oblique_fov":55,"frames":records},"  "));f.close()
 # Controlled 40-second ritual staging using the production ritual owner.
 # Diagnostic global transforms changed the player camera local translation.
 eye.position=Vector3(0,ShorePlayer.CAMERA_EYE_HEIGHT,0);eye.rotation=Vector3.ZERO
 var ritual:=game.get_node("ShoreRitual")
 game._frame_target(Vector3(60,-110,245),Vector3(0,50,196))
 var ritual_camera:=eye.global_transform
 if ritual_camera.origin.distance_to(Vector3(60,-110+ShorePlayer.CAMERA_EYE_HEIGHT,245))>0.01:
  push_error("RITUAL_CAPTURE_FAIL camera left playable causeway");await game._quit_cleanly(2);return
 var ritual_records:Array=[]
 DirAccess.make_dir_recursive_absolute(OUT+"ritual-playable")
 DirAccess.make_dir_recursive_absolute(OUT+"ritual-oblique")
 ritual._begin()
 for frame in 400:
  ritual._physics_process(0.1)
  eye.global_transform=ritual_camera
  # Track the rising surface while preserving the through-opening heading.
  eye.global_position.y=ritual_camera.origin.y+ShoreRedSeaState.rise
  game.get_node("ChasmProgression").force_influence_for_qa(1.0)
  rig._process(0.1)
  if frame%4==0:
   ritual_records.append({"frame":frame,"age":ritual.age,"pressure":rig.finale_pressure,"eye":str(eye.global_transform),"head":str(rig._head_pose),"optical":str(rig._watch_origin.global_position),"body_angles":str(rig._spine_angles),"gaze":rig.attention_metrics()})
   await save_frame(OUT+"ritual-playable/%03d.png"%frame)
   eye.global_transform=oblique
   await save_frame(OUT+"ritual-oblique/%03d.png"%frame)
 ritual.reset_effects()
 var rf:=FileAccess.open(OUT+"ritual-manifest.json",FileAccess.WRITE);rf.store_string(JSON.stringify({"kind":"controlled production ritual clock; camera follows flood height; ordinary input verified separately","duration_seconds":40,"capture_interval_seconds":0.4,"frames":ritual_records},"  "));rf.close()
 print("LIGHTHOUSE_PRESENTATION_CAPTURE_PASS acquisition_frames=120x2 ritual_frames=100x2")
 await game._quit_cleanly(0)
func save_frame(path:String)->void:
 for i in 2:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(path)
