extends SceneTree
## Continuous input route certification. Never assigns position or disables physics.
var game: Node3D
var player: ShorePlayer
var failures: Array = []
var stages: Array = []
var lane := 0.0
var sprint := false
var jumping := false
var jumps := 0
var ticks := 0
var max_depth := 0.0
var out := ""
var frames := []
var previous_usec := 0
var section := "startup"
func sample_frame() -> void:
 var now:=Time.get_ticks_usec()
 if previous_usec>0: frames.append([section,(now-previous_usec)/1000.0,str(player.position)])
 previous_usec=now
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
 if not ok: failures.append(message); push_error(message)
func walk(at: Vector3, gallery := false) -> void:
 if not failures.is_empty(): return
 Input.action_press("move_forward")
 if sprint and gallery: Input.action_press("sprint")
 var reached := false
 for frame in 2200:
  var direction := Vector2(at.x-player.position.x,at.z-player.position.z)
  if direction.length()<0.24: reached=true; break
  player.rotation.y=atan2(-direction.x,-direction.y)
  if jumping and gallery and jumps<32 and ticks%90==0:
   Input.action_press("swim"); jumps+=1
  elif gallery: Input.action_release("swim")
  await physics_frame
  ticks+=1; max_depth=maxf(max_depth,player.underwater_depth)
  if gallery and player.position.y<at.y-3.0:
   check(false,"fell below route target "+str(at)); break
  if game._is_respawning: check(false,"unexpected fall recovery"); break
 Input.action_release("move_forward"); Input.action_release("sprint")
 if gallery: Input.action_release("swim")
 if not reached:
  for index in player.get_slide_collision_count():
   var hit := player.get_slide_collision(index)
   print("R3_CONTACT ",hit.get_collider().get_path()," normal=",hit.get_normal())
 check(reached,"unreachable target "+str(at)+" from "+str(player.position))
func point(route: PackedVector3Array, i: int) -> Vector3:
 var d := route[mini(i+1,route.size()-1)]-route[maxi(0,i-1)]
 return route[i]+Vector3(-d.z,0,d.x).normalized()*lane
func stage(label: String) -> void:
 section=label
 stages.append({"stage":label,"position":str(player.position),"ticks":ticks}); print("R3_ROUTE ",label)
func run() -> void:
 out=OS.get_environment("SHORE_R3_OUT")
 if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
 DirAccess.make_dir_recursive_absolute(out)
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--lane="): lane=float(arg.trim_prefix("--lane="))
  sprint=sprint or arg=="--sprint"
  jumping=jumping or arg=="--jumps"
 seed(711)
 game=(load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene).instantiate(); root.add_child(game)
 while game.get("atmosphere_ready")==false: await process_frame
 player=game.get_node("Player")
 RenderingServer.frame_post_draw.connect(sample_frame)
 var world := game.get_node("ShoreWorld")
 var gallery := world.get_node("Abyss/DescentRoute")
 var route: PackedVector3Array=gallery.route_points
 var basin := gallery.get_node("RedTidalBasin")
 for i in 30: await physics_frame
 stage("normal-spawn")
 stage("coastal-road")
 for z in range(-27,63,4): await walk(Vector3(world.road_center(z),0,z))
 var trail=world.get_node("Terrain/HillMaintenanceSteps")
 stage("forest-hill-out")
 for at in trail.route: await walk(at)
 stage("forest-hill-return")
 for i in range(trail.route.size()-2,-1,-1): await walk(trail.route[i])
 await walk(Vector3(world.road_center(63),0,63))
 stage("road-to-rim")
 for z in range(67,139,4): await walk(Vector3(world.road_center(z),0,z))
 await walk(route[0]); stage("entry")
 for i in range(1,route.size(),4): await walk(point(route,i),true)
 await walk(route[-1],true); stage("gallery-bottom")
 for i in range(1,basin.approach.size()-1): await walk(basin.approach[i])
 for i in 180: await physics_frame
 check(player.is_swimming and player.underwater_depth>4,"did not reach deep submerged join")
 stage("submerged")
 Input.action_press("swim")
 for i in range(basin.approach.size()-3,0,-1): await walk(basin.approach[i])
 Input.action_release("swim")
 await walk(basin.approach[0])
 for i in 30: await physics_frame
 check(player.is_on_floor() and not player.is_in_water,"submerged return not dry")
 stage("dry-return")
 # Renew the bounded jump budget for the uphill direction.
 jumps=0
 for i in range(route.size()-2,0,-4): await walk(point(route,i),true)
 await walk(route[0],true); stage("returned-entry")
 for z in range(134,125,-4): await walk(Vector3(world.road_center(z),0,z))
 stage("returned-road")
 check(player.is_on_floor(),"return not grounded")
 var f := FileAccess.open(out+"/result.json",FileAccess.WRITE)
 f.store_string(JSON.stringify({"frames":frames,"passed":failures.is_empty(),"failures":failures,"stages":stages,"lane":lane,"sprint":sprint,"jump_spam":jumping,"max_jumps_per_direction":32,"max_depth":max_depth,"ticks":ticks,"policy":"Normal spawn; input actions and yaw steering only; physics continuously enabled; no P/R/position assignments."},"  ")); f.close()
 print("R3_ROUTE_","PASS" if failures.is_empty() else "FAIL")
 RenderingServer.frame_post_draw.disconnect(sample_frame)
 await game._quit_cleanly(0 if failures.is_empty() else 2)
