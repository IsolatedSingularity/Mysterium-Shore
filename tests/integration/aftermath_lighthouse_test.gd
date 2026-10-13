extends SceneTree
var failed := false
var checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	checks+=1
	if not ok: failed=true; push_error("AFTERMATH_FAIL "+label)
func run() -> void:
	seed(711)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for i in 4: await physics_frame
	var tower: ShoreLighthouse=game.get_node("ShoreWorld/LighthouseLandmark")
	var ritual=game.get_node("ShoreRitual")
	var player=game.get_node("Player")
	check(not tower.aftermath_motion.active,"fresh session")
	game._on_abyss_fall(player)
	await create_timer(2.5).timeout
	check(not tower.aftermath_motion.active,"ordinary fall")
	for key in [false,true]:
		ritual._begin(); ritual._physics_process(4.0)
		game._debug_respawn(key)
		check(not tower.aftermath_motion.active and not ritual.completed,"precompletion cancellation")
	# Production completion and real recovery tween, not directly enabling state.
	ritual._begin(); ritual._physics_process(18.5)
	check(ritual.completed and tower.persistent_red,"completion semantics retained")
	check(not tower.aftermath_motion.active,"no opening during fade out")
	await create_timer(1.0).timeout
	check(not tower.aftermath_motion.active,"no opening while recovery remains obscured")
	await create_timer(1.5).timeout
	check(tower.aftermath_motion.active and tower.aftermath_motion.opening,"opening at visible recovery")
	check(game._fade_rect.color.a==0.0,"visible opening")
	var age: float=tower.aftermath_motion.age
	game._debug_respawn(false); game._debug_respawn(true)
	check(tower.aftermath_motion.age>=age,"R/P do not restart opening")
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var optical_local := Vector3(0,tower.deck_height+0.04*tower.lantern_axial_scale,0)
	var dimensions: Vector3=tower._head.get_node("LanternRoom").mesh.get_aabb().size
	var max_joint := 0.0
	var max_attach := 0.0
	var max_beam := 0.0
	var max_seat := -INF
	# One opening and one recurrence, not an exhaustive pose sweep.
	for frame in 2400:
		tower.aftermath_motion.advance(1.0/60.0)
		tower.update_abyss_watch(float(frame%2),Vector3(-20,1.7,28))
		check(tower._approach_offset==Vector3.ZERO,"root translated")
		for i in 8:
			var local_angle: float=tower._spine_angles[i]-(tower._spine_angles[i-1] if i>0 else 0.0)
			max_joint=maxf(max_joint,absf(local_angle))
			check(absf(local_angle)<=tower.MAX_SPINE_JOINT,"joint limit")
		check(absf(tower._head_pose.basis.determinant()-1.0)<0.0001,"rigid crown basis")
		max_attach=maxf(max_attach,(tower.rig_to_render*(tower._head_pose*optical_local)).distance_to(tower._watch_origin.global_position))
		max_beam=maxf(max_beam,acos(clampf(tower.attention_metrics().beam_dot,-1,1)))
		var inv: Transform3D=tower._head_pose.affine_inverse()*tower._neck_pose
		var projection: float=Vector3.UP.cross(inv.basis.y).length()
		max_seat=maxf(max_seat,maxf(inv.origin.y+tower.neck_radius*projection,(inv*(Vector3.UP*tower.neck_length)).y+tower.neck_radius*0.95*projection))
	check(max_seat<0.02,"seat below crown gallery")
	check(max_attach<0.02,"WatchOrigin attachment")
	check(rad_to_deg(max_beam)<5.1,"bounded beam search")
	check(dimensions==tower._head.get_node("LanternRoom").mesh.get_aabb().size,"crown mesh dimensions")
	check(tower.aftermath_motion.event_id>=1,"later irregular event")
	var a=preload("res://src/world/lighthouse_aftermath.gd").new()
	var b=preload("res://src/world/lighthouse_aftermath.gd").new()
	a.begin(711,true); b.begin(711,true)
	for i in 2400: a.advance(1.0/60.0)
	for i in 1200: b.advance(1.0/30.0)
	check(absf(a.strain-b.strain)<0.0001,"frame-rate independent impulse")
	check(a.event_id==b.event_id and absf(a.event_age-b.event_age)<0.0001,"frame-rate independent recurrence")
	var prior_tip: float=tower._spine_angles[-1]
	for target in [Vector3(0,1,0),Vector3(60,-110,245),Vector3(-100,2,10)]:
		tower.update_abyss_watch(1.0,target)
		check(absf(tower._spine_angles[-1]-prior_tip)<0.00001,"proximity does not deepen rest slouch")
	var quiet=preload("res://src/world/lighthouse_aftermath.gd").new()
	quiet.begin(711,false); quiet.advance(0.5)
	check(quiet.active and not quiet.opening and quiet.strain==0.0,"debug return consumes opening")
	quiet.begin(711,true)
	check(quiet.age==0.5 and not quiet.opening,"repeated begin is idempotent")
	var report={"passed":not failed,"checks":checks,"max_joint_degrees":rad_to_deg(max_joint),"attachment_error":max_attach,"max_beam_search_degrees":rad_to_deg(max_beam),"max_seat_plane":max_seat}
	var file=FileAccess.open("res://artifacts/qa/aftermath-lighthouse/safety.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(report,"  ")); file.close()
	print("AFTERMATH_SAFETY_","FAIL" if failed else "PASS"," ",report)
	await game._quit_cleanly(2 if failed else 0)
