extends SceneTree
## Bounded mechanical admission only. This cannot accept the performance/art.
var failures: Array[String]=[]
var checks := 0
var game: Node3D
var player: ShorePlayer
var tower: ShoreLighthouse
var ritual: Node
func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	checks+=1
	if not ok and not failures.has(why): failures.append(why); push_error("PERSONA_FAIL "+why)
func key(code: Key) -> void:
	var e := InputEventKey.new(); e.physical_keycode=code; e.pressed=true
	Input.parse_input_event(e); Input.flush_buffered_events(); await process_frame
	e=InputEventKey.new(); e.physical_keycode=code; e.pressed=false
	Input.parse_input_event(e); Input.flush_buffered_events(); await process_frame
	await physics_frame
func mesh_hash(node: MeshInstance3D) -> String:
	var hash := HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(var_to_bytes(node.mesh.surface_get_arrays(0)))
	return hash.finish().hex_encode()
func run() -> void:
	var out := OS.get_environment("SHORE_HYDRA_OUT")
	if out.is_empty(): out="res://artifacts/qa/hydra"
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load("res://scenes/main.tscn").instantiate(); root.add_child(game)
	player=game.get_node("Player"); tower=game.get_node("ShoreWorld/LighthouseLandmark"); ritual=game.get_node("ShoreRitual")
	for i in 10: await physics_frame
	var baseline=load("res://artifacts/qa/hydra/history/baseline_lighthouse.gd").new()
	game.add_child(baseline); baseline.build(); baseline.set_process(false); baseline.hide()
	var preserved := true
	for path in ["LowerMasonry","Neck/NeckStem","Neck/NeckSocket","Neck/LanternHead/GalleryCorbel","Neck/LanternHead/GalleryDeck","Neck/LanternHead/LanternRoom"]:
		preserved=preserved and mesh_hash(tower._rig.get_node(path))==mesh_hash(baseline._rig.get_node(path))
	for i in 8:
		for prefix in ["SpineSection","SpineSocket"]:
			preserved=preserved and mesh_hash(tower._spine[i].get_node(prefix+str(i)))==mesh_hash(baseline._spine[i].get_node(prefix+str(i)))
	check(preserved,"primary vertex/normal/index/UV buffers preserved")
	check(not tower.aftermath_motion.active and not tower.hydra.visible,"fresh state")
	for code in [KEY_R,KEY_P]:
		ritual._begin(); ritual._physics_process(3.0); await key(code)
		check(not ritual.completed and not tower.aftermath_motion.active,"precompletion R/P cancellation")
	ritual._begin(); ritual._physics_process(18.5)
	check(ritual.completed and not tower.aftermath_motion.active,"completion before visible recovery")
	await create_timer(1.0).timeout
	check(not tower.aftermath_motion.active,"no change through obscured recovery")
	await create_timer(1.5).timeout
	check(tower.aftermath_motion.active and ritual._hydra_recovered and game._fade_rect.color.a==0,"natural visible recovery arms progression")
	var still_position := player.position
	await create_timer(1.0).timeout
	check(tower.aftermath_motion.growth_age<0,"main spasm and attention precede rear birth")
	await create_timer(3.3).timeout
	var trigger_position := player.position
	check(tower.aftermath_motion.growth_age>=0.0,"rear branch starts automatically after visible recovery")
	check(Vector2(player.position.x-still_position.x,player.position.z-still_position.z).length()<0.05,"zero walking required for birth")
	check(tower.aftermath_motion.growth_seconds==5.2,"authorized aggressive birth duration")
	var prior: float=tower.aftermath_motion.growth_age
	await key(KEY_R); await key(KEY_P)
	check(tower.aftermath_motion.growth_age>=prior,"R/P preserve once-only birth")
	game.process_mode=Node.PROCESS_MODE_DISABLED
	for source_chain in 2:
		var control=load("res://src/world/lighthouse_aftermath.gd").new()
		var impulse=load("res://src/world/lighthouse_aftermath.gd").new()
		for rig in [control,impulse]:
			rig.begin(711,false); rig.growth=1; rig.growth_age=10; rig._next_event=1000
		if source_chain==0: impulse.joints[7]=0.6; impulse.joint_velocity[7]=0.5
		else: impulse.secondary_joints[4]=0.6; impulse.secondary_velocity[4]=0.5
		control.advance(1.0/120.0); impulse.advance(1.0/120.0)
		var received: float=absf(impulse.secondary_joints[0]-control.secondary_joints[0]) if source_chain==0 else absf(impulse.joints[2]-control.joints[2])
		check(received>0.000001,"continuous member-to-other-branch reaction chain "+str(source_chain))
	for source_chain in 2:
		var control=load("res://src/world/lighthouse_aftermath.gd").new()
		var impulse=load("res://src/world/lighthouse_aftermath.gd").new()
		for rig in [control,impulse]:
			rig.begin(711,false); rig.growth=1; rig.growth_age=10; rig._next_event=1000
		if source_chain==0: impulse.lateral_joints[2]=0.6
		else: impulse.minds.body_yaw.y=deg_to_rad(8)
		control.advance(1.0/120.0); impulse.advance(1.0/120.0)
		var received: float=absf(impulse.junction_twist-control.junction_twist) if source_chain==0 else absf(impulse.lateral_joints[2]-control.lateral_joints[2])
		check(received>0.0000001,"continuous twisting reaction chain "+str(source_chain))
	var max_joint := 0.0
	var max_gap := 0.0
	var max_optical := 0.0
	var max_beam := 0.0
	var min_clearance := INF
	var initial_dimensions: Vector3=tower._head.get_node("LanternRoom").mesh.get_aabb().size
	# Cover the whole emergence and one completed performance at 10Hz, not a
	# long performance or exhaustive temporal sweep.
	for sample in 420:
		tower._pose_delta=0.1
		tower.aftermath_motion.advance(0.1)
		tower.update_abyss_watch(0.0,Vector3(-20,2,28))
		check(tower._approach_offset==Vector3.ZERO,"root remains fixed")
		for i in range(1,8):
			var rotation := tower._spine_poses[i-1].basis.inverse()*tower._spine_poses[i].basis
			max_joint=maxf(max_joint,absf(rotation.get_rotation_quaternion().get_angle()))
		check(absf(tower._head_pose.basis.determinant()-1.0)<0.0001,"primary rigid basis")
		check(absf(tower.hydra.head_pose.basis.determinant()-1.0)<0.0001,"secondary rigid basis")
		check(tower.hydra.head_pose.basis.y.angle_to(tower.hydra.poses[-1].basis.y)<=deg_to_rad(12.01),"secondary crown follows curved seat within twelve degrees")
		check(tower._head.get_node("LanternRoom").mesh.get_aabb().size==initial_dimensions,"primary crown dimensions")
		max_gap=maxf(max_gap,tower.hydra.metrics().attachment_gap)
		var expected: Transform3D=tower._spine_poses[tower.hydra.ATTACH_SECTION]*Transform3D(Basis.IDENTITY,Vector3(0,7000,12000))
		check(tower.hydra.attachment.is_equal_approx(expected),"stable authored rear attachment")
		max_optical=maxf(max_optical,(tower.rig_to_render*(tower.hydra.head_pose*Vector3(0,14400,0))).distance_to(tower.hydra.optical.global_position))
		var ray: Vector3=-tower.hydra.head_pose.basis.z
		check(tower._head_pose.basis.y.angle_to(tower._neck_pose.basis.y)<=deg_to_rad(12.01),"primary crown follows seat within twelve degrees")
		check((-tower._beacon_pivot.global_basis.orthonormalized().z).angle_to(-tower._head_pose.basis.z)<0.001,"primary beam agrees with crown")
		max_beam=maxf(max_beam,rad_to_deg(ray.angle_to(-tower.hydra.beacon.global_basis.orthonormalized().z)))
		# Beyond the broad shared junction, sample the secondary centerline
		# against every primary drum capsule. Intended junction overlap excluded.
		for j in range(2,5):
			if tower.hydra.exposed[j]<1000: continue
			var p: Vector3=tower.hydra.poses[j]*Vector3(0,tower.hydra.exposed[j]*0.5,0)
			if p.distance_to(tower.hydra.attachment.origin)<55000: continue
			for k in 8:
				var a: Vector3=tower._spine_poses[k].origin
				var b: Vector3=tower._spine_poses[k]*Vector3(0,tower.spine_length,0)
				var closest := Geometry3D.get_closest_point_to_segment(p,a,b)
				min_clearance=minf(min_clearance,p.distance_to(closest)-tower._body_radius(k)-tower.hydra.RADII[j])
	check(max_joint<=tower.MAX_SPINE_JOINT,"existing 22-degree primary joint safety")
	check(max_gap<0.02 and max_optical<0.02,"secondary attachment/optical precision")
	check(max_beam<=0.06,"secondary beam agrees with visible crown, partial player gaze explicitly allowed in v3")
	check(min_clearance>0,"sampled non-junction cross-body clearance")
	check(tower.aftermath_motion.growth==1.0,"growth completes")
	check(tower.hydra.exposed==PackedFloat32Array(tower.hydra.LENGTHS),"complete rigid member lengths")
	check(tower.hydra.ATTACH_SECTION==2 and tower.aftermath_motion.JUNCTION_SECTION==2,"lower branch and physical load share section two")
	check(tower.hydra.LENGTHS.reduce(func(total,value): return total+value,0.0)==202000.0,"authorized longer secondary chain")
	var ambience=game.get_node("Ambience")
	ambience._process(0.1)
	check(ambience._hydra_voices.size()==8,"eight authored voices")
	for source in ambience._hydra_voices:
		check(source.bus=="Hollow" and source.playing,"voice routed and active")
		check(source.stream.loop_end==418950,"complete 19-second voice loop after compression")
	var a=preload("res://src/world/lighthouse_aftermath.gd").new()
	var b=preload("res://src/world/lighthouse_aftermath.gd").new()
	a.begin(711,true); b.begin(711,true); a.begin_growth(5.2); b.begin_growth(5.2)
	for i in 1200: a.advance(1.0/60.0)
	for i in 600: b.advance(1.0/30.0)
	check(absf(a.strain-b.strain)<0.0001 and a.event_id==b.event_id,"30/60Hz shared state agreement")
	for i in 8: check(absf(a.joints[i]-b.joints[i])<0.0001,"30/60Hz primary angular state agreement")
	for i in 5: check(absf(a.secondary_joints[i]-b.secondary_joints[i])<0.0001,"30/60Hz secondary angular state agreement")
	var largest_quiet_window := 0.0
	var quiet_window := 0.0
	for i in 1200:
		a.advance(1.0/60.0)
		var speed := 0.0
		for velocity in a.joint_velocity: speed=maxf(speed,absf(velocity))
		quiet_window=quiet_window+1.0/60.0 if speed<0.05 else 0.0
		largest_quiet_window=maxf(largest_quiet_window,quiet_window)
	check(largest_quiet_window<1.0,"continuous breath avoids prolonged whole-body stillness")
	persona_checks()
	v4_checks()
	var report={"passed":failures.is_empty(),"failures":failures,"checks":checks,"primary_mesh_buffers_exact":preserved,
		"trigger_position":str(trigger_position),"max_primary_joint_degrees":rad_to_deg(max_joint),"max_attachment_gap":max_gap,
		"max_optical_error":max_optical,"max_secondary_beam_degrees":max_beam,"minimum_sampled_cross_body_clearance":min_clearance,
		"scope":"Bounded safety only; no artistic acceptance or exhaustive collision certification."}
	report["longest_quiet_window_seconds"]=largest_quiet_window
	var f=FileAccess.open(out+"/persona-safety.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(report,"  ")); f.close()
	print("PERSONA_SAFETY_","PASS" if failures.is_empty() else "FAIL"," ",report)
	await game._quit_cleanly(0 if failures.is_empty() else 2)

func persona_checks() -> void:
	var motion=preload("res://src/world/lighthouse_aftermath.gd").new()
	motion.begin(711,true); motion.begin_growth(5.2)
	var seen := [{},{}]; var optical := [{},{}]; var reversed := false; var rebound := false
	var independent := 0; var rows := []
	for i in 750:
		motion.minds.observe(0.1,Vector3(3,1.5,84),Vector3.UP)
		motion.advance(0.1)
		var mind=motion.minds
		for h in 2: seen[h][mind.states[h]]=true; optical[h][mind.optics[h]]=true
		if motion.growth==1.0:
			if mind.states[0]!=mind.states[1]: independent+=1
			reversed=reversed or mind.dominant==1
			rebound=rebound or mind.counterpull < -0.2
		rows.append(motion.telemetry())
	check(independent>200,"independent gestures persist during stationary player")
	check(reversed and rebound,"stationary conflict releases into rebound and role reversal")
	for h in 2:
		check(seen[h].size()>=5,"both heads develop distinct held gestures")
		# V4 explicitly makes RED optional/rare; priority states must still occur.
		check(optical[h].has(0) and optical[h].has(2) and optical[h].has(3),"STATIC BLACK WHITE occur independently")
	var before: float=motion.minds.stationary
	motion.minds.observe(0.1,Vector3(3,1.5,84.4),Vector3.UP); motion.advance(0.1)
	check(before>20 and motion.minds.last_stationary>20,"movement retains memory of long stationary interval")
	var out := OS.get_environment("SHORE_HYDRA_OUT")
	var file=FileAccess.open(out+"/persona-stationary-trace.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(rows)); file.close()

func v4_checks() -> void:
	var motion=preload("res://src/world/lighthouse_aftermath.gd").new()
	motion.begin(711,true)
	var stages := {}
	var growth_rate := 0.0
	var slow_rate := 0.0
	var last := 0.0
	var seen_static := [false,false]
	var seen_off := [false,false]
	for tick in 2800:
		if tick==456: motion.begin_growth(5.2)
		motion.advance(1.0/120.0)
		stages[motion.performance_stage]=true
		if motion.growth_age>0:
			check(motion.growth>=last,"birth reveal never retracts a structural connection")
			var rate: float=(motion.growth-last)*120.0
			if motion.growth_age<1.4: slow_rate=maxf(slow_rate,rate)
			growth_rate=maxf(growth_rate,rate); last=motion.growth
		for h in 2:
			seen_static[h]=seen_static[h] or motion.static_envelope[h]>0.7
			seen_off[h]=seen_off[h] or (motion.minds.static_release[h]>0 and motion.minds.static_release[h]<0.2)
	for phase in ["disturbance","suppressed_pressure","breakout","struggle","failed_separation","heavy_recovery","living"]:
		check(stages.has(phase),"complete birth phrase: "+phase)
	check(growth_rate>slow_rate*4.0,"rapid breakout is distinct from suppressed pressure")
	check(not motion.minds.locked,"opening releases persona planner")
	for h in 2: check(seen_static[h] and seen_off[h],"static onset and release shared events head "+str(h))
	var audio=game.get_node("Ambience")._interference
	check(audio.sources.size()==2,"dedicated head-local interference sources")
	for source in audio.sources: check(source.bus=="Hollow" and source.max_db<=-10,"static preserves existing routing and bounded source gain")
