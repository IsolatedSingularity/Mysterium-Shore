extends SceneTree
## Fixed-view acquisition sweep and independent crown proportion references.
const OUT:="res://artifacts/qa/r1-extreme/presentation/"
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
 print("LIGHTHOUSE_PRESENTATION_CAPTURE_PASS acquisition_frames=240x2 crown_profiles=3")
 await game._quit_cleanly(0)
func save_frame(path:String)->void:
 for i in 2:await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png(path)
func proportions()->void:
 var world:=Node3D.new();root.add_child(world)
 var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color("182a30");world.add_child(env)
 var eye:=Camera3D.new();eye.fov=55;eye.far=240000;world.add_child(eye);eye.make_current()
 for spec in [["compact",34.2,286000.0],["tall",34.2,429000.0],["rejected-proportions",47.88,600600.0]]:
  eye.transform=Transform3D.IDENTITY
  var rig:=ShoreLighthouse.new();rig.lantern_radius_scale=spec[1];rig.lantern_axial_scale=spec[2];world.add_child(rig);rig.build();rig.set_process(false)
  rig.update_abyss_watch(0,Vector3.ZERO);rig._beacon_pivot.hide();rig._reef_root.hide();rig._contact_light.hide()
  for mesh in rig._rig.find_children("*","MeshInstance3D",true,false):
   if not rig._head.is_ancestor_of(mesh):mesh.hide()
  var frame:=rig._head.global_transform
  eye.global_position=frame*Vector3(90000,40000,130000);eye.look_at(frame*Vector3(0,25000,0),Vector3.UP)
  await save_frame(OUT+String(spec[0])+"-crown.png")
  rig.queue_free();await process_frame
 world.queue_free();await process_frame
