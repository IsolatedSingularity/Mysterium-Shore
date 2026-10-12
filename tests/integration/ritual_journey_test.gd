extends SceneTree
## Full ordinary-input road/descent/basin journey. No position assignment.
var game: Node3D
var player: ShorePlayer
var failed := false
var max_y := -1000.0
var samples: Array = []
var out := ""
var stages: Array = []
var failures: Array = []
var max_depth := 0.0
var max_events := 0
var max_released := 0
var min_crown_y := INF
var cancel_observed := -1.0
var completion_age := -1.0
var reset_count := 0
var look_checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed=true; failures.append(message); push_error("RITUAL_JOURNEY_FAIL "+message)
func stage(label: String) -> void:
	stages.append({"stage":label,"position":str(player.position),"physics_frame":Engine.get_physics_frames()})
	print("JOURNEY_STAGE ",label," position=",player.position)
func walk(at: Vector3) -> void:
	if failed: return
	Input.action_press("move_forward")
	var reached := false
	for frame in 2200:
		var direction := Vector2(at.x-player.position.x,at.z-player.position.z)
		if direction.length()<0.24: reached=true; break
		player.rotation.y=atan2(-direction.x,-direction.y)
		await physics_frame
		max_depth=maxf(max_depth,player.underwater_depth)
	Input.action_release("move_forward")
	check(reached,"cannot walk to "+str(at)+" from "+str(player.position))
func capture(label: String,target: Vector3) -> void:
	var toward: Vector3 = target-player.get_node("FirstPersonCamera").global_position
	player.rotation.y=atan2(-toward.x,-toward.z)
	player._camera_pitch=atan2(toward.y,Vector2(toward.x,toward.z).length())
	for i in 8: await physics_frame
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+label+".png")
func run() -> void:
	out=OS.get_environment("SHORE_R2_OUT")+"/"
	if out=="/" or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	player=game.get_node("Player")
	var world := game.get_node("ShoreWorld")
	var abyss := world.get_node("Abyss") as ShoreAbyss
	var basin := world.get_node("Abyss/DescentRoute/RedTidalBasin")
	var ocean := world.get_node("Ocean") as ShoreOcean
	var ritual := game.get_node("ShoreRitual")
	var lighthouse := world.get_node("LighthouseLandmark") as ShoreLighthouse
	var breakoff := ritual._breakoff as Node3D
	player.debug_respawn_requested.connect(func(): reset_count+=1)
	for i in 30: await physics_frame
	stage("normal-spawn")
	for z in range(-27,139,4): await walk(Vector3(world.road_center(z),0,z))
	stage("road-to-rim")
	var route: PackedVector3Array=abyss._route.route_points
	await walk(route[0])
	for i in range(1,route.size(),4): await walk(route[i])
	await walk(route[-1])
	stage("gallery-bottom")
	if failed: await finish(); return
	await capture("basin-arrival",ocean.signals.red.node.global_position)
	var end: Vector3=basin.approach[0]
	var tangent := (route[-1]-route[-2]).normalized()
	await walk(end+tangent*3.8)
	for i in range(1,basin.approach.size()-1): await walk(basin.approach[i])
	for i in 180: await physics_frame
	check(player.is_swimming and player.underwater_depth>4,"submerged stairs did not enter deep water")
	stage("stairs-to-swim")
	# Ordinary held Space returns along the submerged stairs to dry ground.
	Input.action_press("swim")
	for i in range(basin.approach.size()-3,0,-1): await walk(basin.approach[i])
	Input.action_release("swim")
	await walk(basin.approach[0])
	for i in 30: await physics_frame
	check(player.is_on_floor() and not player.is_in_water,"dry stair return failed")
	stage("swim-to-dry-return")
	for i in range(1,basin.approach.size()-1): await walk(basin.approach[i])
	for i in 180: await physics_frame
	var binding: Node3D=ocean.signals.red.interaction
	var outward: Vector3=basin.approach[2]-binding.global_position
	outward.y=0; outward=outward.normalized()
	await walk(binding.global_position+outward*1.65)
	if failed: await finish(); return
	await capture("relic-binding",binding.global_position)
	check(player.get_node("FirstPersonCamera").global_position.distance_to(binding.global_position)<2.5,"submerged binding out of reach")
	stage("relic-reached")
	for i in 10: await physics_frame
	Input.action_press("interact"); await physics_frame; await physics_frame
	Input.action_release("interact")
	check(ocean.signals.red.collected and basin.response_count==1,"reachable binding did not release")
	if failed: await finish(); return
	var start_y := player.position.y
	max_y=start_y
	var cancel_at := -1.0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cancel-at="): cancel_at=float(arg.trim_prefix("--cancel-at="))
	var cancelled := false
	var greatest_rise := 0.0
	var timeline := [0.5,3.5,10.0,14.0,16.0,17.5,18.4]
	var next_sample := 0
	for frame in int((ShoreExperience.RITUAL_SECONDS+5.0)*60):
		await physics_frame
		if failed: break
		if frame%60==0:
			samples.append({"frame":frame,"phase":ritual.phase,"age":ritual.age,"y":player.position.y,"water":ShoreRedSeaState.LEVEL+ShoreRedSeaState.rise,"underwater":player.underwater_depth})
		greatest_rise=maxf(greatest_rise,ShoreRedSeaState.rise)
		check(player.get_node("FirstPersonCamera").fov==69,"FOV changed")
		max_events=maxi(max_events,breakoff.events.size())
		max_released=maxi(max_released,breakoff.released.filter(func(t): return t>=0).size())
		for facet in 32:
			var angle := TAU*facet/32.0
			var radius: float=730.0*lighthouse.lantern_radius_scale
			for height in [lighthouse.deck_height,lighthouse.deck_height+0.08*lighthouse.lantern_axial_scale]:
				var corner: Vector3=lighthouse._head.global_transform*Vector3(sin(angle)*radius,height,cos(angle)*radius)
				min_crown_y=minf(min_crown_y,corner.y)
		if ritual.recovery_count==1 and completion_age<0: completion_age=ritual.age
		if ritual.age>=0 and ritual.recovery_count==0:
			max_y=maxf(max_y,player.position.y)
		if next_sample<timeline.size() and ritual.age>=timeline[next_sample]:
			var previous_yaw := player.rotation.y
			# Camera orientation is the same test-controlled look input as the route;
			# physics, position, ritual and camera updates remain production-owned.
			await capture("ritual-%.1f"%timeline[next_sample],Vector3(0,20,196))
			check(absf(player.get_node("FirstPersonCamera").rotation.x-player._camera_pitch)<0.08,"ritual locks look pitch")
			look_checks+=1
			player.rotation.y=previous_yaw
			samples.append({"timeline":timeline[next_sample],"age":ritual.age,"minimum_rendered_lantern_y":min_crown_y,"breakoff":breakoff.telemetry()})
			next_sample+=1
		if frame%180==0:
			Input.action_press("interact")
		elif frame%180==2: Input.action_release("interact")
		if cancel_at>=0 and not cancelled and ritual.age>=cancel_at:
			cancel_observed=ritual.age
			var key := InputEventKey.new(); key.physical_keycode=KEY_R; key.pressed=true
			Input.parse_input_event(key); cancelled=true
			await physics_frame
			key=InputEventKey.new(); key.physical_keycode=KEY_R; key.pressed=false
			Input.parse_input_event(key)
	check(basin.response_count==1,"duplicate release")
	check(player.position.distance_to(player._spawn_position)<2.0,"recovery did not return to spawn")
	check(ShoreRedSeaState.rise==0.0 and player.forced_upflow==0.0 and player.ritual_shake==0.0,"temporary state survived reset")
	check(ShoreRedSeaState.rise_velocity==0 and ShoreRedSeaState.agitation==0,"temporary water velocity/agitation")
	for i in breakoff.pieces.size():
		check(breakoff.pieces[i].position==breakoff.origins[i] and breakoff.pieces[i].rotation==Vector3.ZERO and breakoff.released[i]<0,"fragment restoration")
	check((breakoff._dust+breakoff._chips).all(func(p): return not p.emitting and not p.visible),"particle cleanup")
	check(breakoff._voices.all(func(v): return not v.playing) and breakoff.events.is_empty(),"fracture voice/ledger cleanup")
	var ambience := game.get_node("Ambience")
	check(not basin._response.playing and not ritual._horn.playing and not ambience._siren.playing,"ritual voices cleanup")
	check(ambience._ritual_age<0 and ambience._flood_flow.volume_db==-80,"ritual mix cleanup")
	check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Environment")))<0.01,"Environment bus cleanup")
	check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Score"))+3)<0.01,"Score bus cleanup")
	check(player.underwater_depth==0 and player.camera_immersion==0 and player.camera_water_depth==0,"optical cleanup")
	check(game._fade_rect.color.a==0 and not game._is_respawning and player.is_physics_processing(),"recovery/fade owner cleanup")
	check(game.get_node("ShoreExploration")._hint_age<0,"HUD cleanup")
	if cancel_at<0:
		check(max_y>start_y+18.0 and greatest_rise>23.5,"flood did not visibly carry player")
		check(ritual.recovery_count==1 and world.get_node("LighthouseLandmark").persistent_red,"aftermath not completed once")
		check(completion_age>=18.5 and completion_age<18.54,"18.5-second completion")
		check(max_events>0 and max_released>0,"no actual contact/destruction on ordinary route")
		check(min_crown_y<0,"rendered lantern never enters below the rim")
		for i in 1100: await physics_frame
		check(ritual.recovery_count==1 and ritual.phase=="aftermath","persistent aftermath owner")
		check(lighthouse._aftermath._towers.size()==8 and lighthouse._aftermath.revealed,"eight-tower aftermath")
		await capture("aftermath",Vector3(-1400,300,1200))
	else:
		check(cancelled and reset_count==1 and cancel_observed>=cancel_at and cancel_observed<cancel_at+0.20,"physical R cancellation window")
		check(ritual.recovery_count==0 and not ritual.completed and not lighthouse.persistent_red,"cancel completed ritual")
		check(not lighthouse._aftermath.revealed,"cancel leaked aftermath")
	stage("recovered")
	# A recovered player must still walk, not only occupy the spawn coordinates.
	await walk(player.position+Vector3(0,0,3))
	stage("recovery-locomotion")
	samples.append({"max_player_lift":max_y-start_y,"max_water_rise":greatest_rise})
	print("RITUAL_JOURNEY_","FAIL" if failed else "PASS"," lift=",max_y-start_y," flood=",greatest_rise)
	await finish()

func finish() -> void:
	Input.action_release("move_forward"); Input.action_release("swim"); Input.action_release("interact")
	var file := FileAccess.open(out+"result.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"failures":failures,"stages":stages,"samples":samples,"max_depth":max_depth,"max_events":max_events,"max_released":max_released,"minimum_crown_y":min_crown_y,"cancel_observed":cancel_observed,"completion_age":completion_age,"physical_R_events":reset_count,"look_checks":look_checks,"engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method(),"physics":game.get_world_3d().direct_space_state.get_class()},"  ")); file.close()
	await game._quit_cleanly(2 if failed else 0)
