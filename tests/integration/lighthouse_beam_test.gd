extends SceneTree
const OUT:="res://artifacts/qa/r1-sixth/beam/"
var failed:=false
func _initialize()->void:call_deferred("run")
func check(ok:bool,message:String)->void:
 if not ok:failed=true;push_error("BEAM_VOLUME_FAIL "+message)
func run()->void:
 if DisplayServer.get_name()=="headless":quit(2);return
 DirAccess.make_dir_recursive_absolute(OUT)
 var world:=Node3D.new();root.add_child(world)
 var env:=WorldEnvironment.new();env.environment=Environment.new();env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color.BLACK;world.add_child(env)
 var cam:=Camera3D.new();cam.fov=69;cam.near=0.16;cam.far=240000;world.add_child(cam);cam.make_current()
 var rig:=ShoreLighthouse.new();world.add_child(rig);rig.build();rig.set_process(false);rig._reef_root.hide();rig._contact_light.hide()
 for mesh in rig._rig.find_children("*","MeshInstance3D",true,false):mesh.visible=mesh.name=="LighthouseBeam"
 var occluder:=MeshInstance3D.new();var quad:=QuadMesh.new();quad.size=Vector2(100000,100000);occluder.mesh=quad
 var black:=StandardMaterial3D.new();black.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;black.albedo_color=Color.BLACK;black.cull_mode=BaseMaterial3D.CULL_DISABLED;occluder.material_override=black;world.add_child(occluder);occluder.hide()
 var records:Array=[]
 for state in [["warm",0.0,0.0],["red",1.0,0.0],["blood",1.0,1.0]]:
  cam.position=Vector3.ZERO;rig.finale_pressure=state[2];rig.update_abyss_watch(state[1],Vector3.ZERO)
  var frame:Transform3D=rig._beacon_pivot.global_transform
  for view in ["side","inside","occluded"]:
   cam.position=frame*Vector3(rig.BEAM_RADIUS*1.7,rig.BEAM_RADIUS*0.2,-rig.BEAM_LENGTH*0.3)
   var target:Vector3=frame*Vector3(0,0,-rig.BEAM_LENGTH*0.3)
   if view=="inside":cam.position=frame*Vector3(0,0,-rig.BEAM_LENGTH*0.3);target=frame.origin
   var direction:Vector3=(target-cam.position).normalized()
   cam.look_at(target,Vector3.FORWARD if absf(direction.dot(Vector3.UP))>0.999 else Vector3.UP)
   occluder.visible=view=="occluded"
   occluder.global_transform=cam.global_transform;occluder.position-=cam.global_basis.z*10.0
   for i in 4:await process_frame
   await RenderingServer.frame_post_draw
   var image:=root.get_texture().get_image();var label:String=state[0]+"-"+view
   image.save_png(OUT+label+".png")
   var lit:=0;var peak:=0.0
   for y in image.get_height():
    for x in image.get_width():
     var c:=image.get_pixel(x,y);var value:=maxf(c.r,maxf(c.g,c.b));peak=maxf(peak,value)
     if value>0.02:lit+=1
   check(lit==0 if view=="occluded" else lit>100,label+" volume coverage or depth clipping")
   records.append({"case":label,"lit_pixels":lit,"peak":peak,"camera":str(cam.global_transform),"optical":str(frame)})
 var f:=FileAccess.open(OUT+"manifest.json",FileAccess.WRITE);f.store_string(JSON.stringify(records,"  "));f.close()
 print("BEAM_VOLUME_","FAIL" if failed else "PASS"," cases=9")
 world.queue_free();await process_frame;ShoreResourceCatalog.clear_for_tests();quit(2 if failed else 0)
