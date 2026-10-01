extends SceneTree
## Fixed-view acquisition sweep and independent crown proportion references.
const OUT:="res://artifacts/qa/r1-fourth/presentation/"
var records:Array=[]
func _initialize()->void:call_deferred("run")
func run()->void:
 if DisplayServer.get_name()=="headless":quit(2);return
 DirAccess.make_dir_recursive_absolute(OUT)
 await proportions()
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
 for frame in 240:
  eye.global_transform=playable;eye.fov=playable_fov
  var influence:=lerpf(0.25,1.0,float(frame)/239)
  game.get_node("ChasmProgression").force_influence_for_qa(influence)
  rig._process(1.0/30.0)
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
  if frame%3==0:
   ritual_records.append({"frame":frame,"age":ritual.age,"pressure":rig.finale_pressure,"eye":str(eye.global_transform),"head":str(rig._head_pose),"optical":str(rig._watch_origin.global_position),"body_angles":str(rig._spine_angles)})
   await save_frame(OUT+"ritual-playable/%03d.png"%frame)
   eye.global_transform=oblique
   await save_frame(OUT+"ritual-oblique/%03d.png"%frame)
 ritual.reset_effects()
 var rf:=FileAccess.open(OUT+"ritual-manifest.json",FileAccess.WRITE);rf.store_string(JSON.stringify({"kind":"controlled production ritual clock; camera follows flood height; ordinary input verified separately","duration_seconds":40,"capture_interval_seconds":0.3,"frames":ritual_records},"  "));rf.close()
 print("LIGHTHOUSE_PRESENTATION_CAPTURE_PASS acquisition_frames=240x2 proportion_views=27")
 await game._quit_cleanly(0)
func save_frame(path:String)->void:
 for i in 2:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(path)
func proportions()->void:
 var world:=Node3D.new();root.add_child(world)
 var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("182a30");world.add_child(env)
 var eye:=Camera3D.new();eye.fov=55;eye.near=10;eye.far=240000;world.add_child(eye);eye.make_current()
 var diagnostics:Array=[]
 for spec in [["candidate",29000.0,32000.0,16.4,26.0,320000.0],["prior-dimensions",32832.0,25000.0,20.52,34.2,286000.0],["wide-crown-only",29000.0,32000.0,16.4,34.2,320000.0]]:
  eye.transform=Transform3D.IDENTITY
  var rig:=ShoreLighthouse.new()
  rig.foundation_radius=spec[1];rig.spine_length=spec[2];rig.body_radius_scale=spec[3];rig.lantern_radius_scale=spec[4];rig.lantern_axial_scale=spec[5]
  world.add_child(rig);rig.build();rig.set_process(false)
  rig._beacon_pivot.hide();rig._reef_root.hide();rig._contact_light.hide()
  for pose in [["rest",0.0,0.0],["watch",1.0,0.0],["finale",1.0,1.0]]:
   eye.transform=Transform3D.IDENTITY
   rig.finale_pressure=pose[2];rig.update_abyss_watch(pose[1],Vector3(60,-90,245))
   var scale:float=rig.apparent_scale*rig.render_scale
   var base:Vector3=rig._rig.global_position
   for view in ["whole","neck-crown","joint"]:
    var target:Vector3=base+Vector3.UP*170000*scale
    var offset:Vector3=(rig._head_pose.basis.x*420000+Vector3.UP*160000)*scale
    if view=="neck-crown":
     target=rig._neck.global_position+rig._neck.global_basis.y.normalized()*26000*scale
     offset=(rig._head_pose.basis.x*95000+Vector3.UP*10000)*scale
    elif view=="joint":
     target=rig._spine[4].global_position
     offset=(rig._head_pose.basis.x*80000+Vector3.UP*15000)*scale
    eye.global_position=target+offset;eye.look_at(target,Vector3.UP)
    var label:String=spec[0]+"-"+pose[0]+"-"+view
    await save_frame(OUT+label+".png")
    diagnostics.append({"file":label+".png","settings":spec,"pose":pose,"camera":str(eye.global_transform),"fov":eye.fov,"head":str(rig._head_pose),"near":eye.near,"diagnostic":true})
  rig.queue_free();await process_frame
 var f:=FileAccess.open(OUT+"proportions-manifest.json",FileAccess.WRITE);f.store_string(JSON.stringify(diagnostics,"  "));f.close()
 world.queue_free();await process_frame
