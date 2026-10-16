extends SceneTree
## Cheap response invariants and targeted cancellation/completion, not full QA.
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,why: String) -> void:
	if not ok: failed=true; push_error("WATER_RESPONSE_FAIL "+why)
func run() -> void:
	var last := 0.0
	for i in 3701:
		var age := float(i)/100
		var rise := ShoreExperience.flood_fraction(age)*24.0
		var v := ShoreExperience.flood_velocity(age)
		check(rise>=last and rise<=24 and v>=0 and v<3,"bounded monotonic envelope")
		if i>0: check(absf((rise-last)*100-ShoreExperience.flood_velocity(age-0.005))<0.006,"analytic velocity versus displacement")
		last=rise
	check(ShoreExperience.RITUAL_SECONDS==18.5 and last==24,"authorized 18.5 s / preserved 24 m")
	check(ShoreExperience.flood_fraction(1.25)==0 and ShoreExperience.flood_fraction(14)==1,"water endpoints")
	check(ShoreExperience.flood_fraction(4)*24>2.8,"decisive early surface movement")
	var previous := 0.0
	for y in 124:
		var d := ShoreExperience.chasm_depth_at(Vector3(0,-y,196))
		check(d>=previous and d<=1,"smooth monotonic height mapping")
		previous=d
	check(ShoreExperience.chasm_depth_at(Vector3(-74,-8,40))==0,"ocean unaffected")
	check(ShoreExperience.chasm_depth_at(Vector3(0,1,196))==0,"rim unaffected")
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	var p := game.get_node("Player") as ShorePlayer
	var r := game.get_node("ShoreRitual")
	for i in 3: await physics_frame
	game.process_mode=Node.PROCESS_MODE_DISABLED
	for influence in [0.0,0.5,0.9,1.0]:
		p.set_abyss_influence(influence)
		check(p.get_node("FirstPersonCamera").fov==69,"FOV influenced")
	# Direct owner stepping is labelled deterministic, not ordinary route evidence.
	r._begin(); r._physics_process(8.0)
	check(ShoreRedSeaState.rise>12 and p.forced_upflow>4,"coupled surface/carrier")
	var basin := game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	basin._sync_water_surface()
	var water: ShaderMaterial=basin.get_node("RedWater").material_override
	check(water.next_pass==null and "cull_disabled" in water.shader.code,"both faces share one material")
	var expected_water={"rise":ShoreRedSeaState.rise,"sea_clock":game.get_node("ShoreWorld/Ocean")._clock,"disturbance_age":-1.0,"agitation":ShoreRedSeaState.agitation,"waves":PackedVector4Array(ShoreSeaState.WAVES)}
	for parameter in expected_water:
		check(water.get_shader_parameter(parameter)==expected_water[parameter],"both faces share physical "+parameter)
	check(absf(game.get_node("ShoreWorld/LighthouseLandmark").finale_pressure-lerpf(0.3,1.0,smoothstep(1.25,17.0,8)))<0.000001,"authorized pressure timing")
	var breakoff := game.get_node("ShoreWorld/Abyss/RitualBreakoff")
	var lighthouse := game.get_node("ShoreWorld/LighthouseLandmark") as ShoreLighthouse
	# Contact is geometric; fracture/impact is causally ordered and resettable.
	breakoff.reset()
	p.position=Vector3(8,-90,199)
	lighthouse.update_abyss_watch(1.0,p.get_node("FirstPersonCamera").global_position)
	lighthouse.finale_pressure=0.3; lighthouse._process(0)
	breakoff.update_contact(2.0,lighthouse,0.016)
	check(breakoff.released.all(func(t): return t<0),"release without contact")
	lighthouse.finale_pressure=1.0; lighthouse._process(0)
	breakoff.update_contact(12.0,lighthouse,0.016)
	check(breakoff.contacts.all(func(t): return t>=0),"rendered crown contacts patches")
	check(breakoff.released.all(func(t): return t<0),"contact must initially resist")
	for tick in 360: breakoff.update_contact(12.0+float(tick)/60,lighthouse,1.0/60)
	check(breakoff.released.all(func(t): return t>=0),"primary and induced secondary release")
	var first_release := INF; var last_release := 0.0
	for t in breakoff.released:
		first_release=minf(first_release,t); last_release=maxf(last_release,t)
	check(last_release-first_release>1.5,"primary and secondary releases are separated")
	check(breakoff.events[-1].age-first_release>2.5,"impact and settling progression continues after detachment")
	for group in 3:
		var impact_age := -1.0; var secondary_age := -1.0
		for event in breakoff.events:
			if event.group!=group: continue
			if event.kind=="shelf_impact" and impact_age<0: impact_age=event.age
			if event.kind=="secondary_fracture": secondary_age=event.age
		check(impact_age>=0 and secondary_age>=impact_age,"secondary failure follows actual authored impact")
	for i in breakoff.pieces.size():
		check(breakoff.pieces[i].position.distance_to(breakoff.origins[i])>1,"substantial detached movement")
	game._debug_respawn(); game._debug_respawn()
	for i in breakoff.pieces.size():
		check(breakoff.pieces[i].position==breakoff.origins[i] and breakoff.pieces[i].rotation==Vector3.ZERO,"exact fracture restoration")
		check(breakoff.released[i]<0,"contact reset")
	check(breakoff._voices.all(func(v): return not v.playing),"all fracture voices stop")
	check(breakoff.events.is_empty(),"event ledger reset")
	check((breakoff._dust+breakoff._chips).all(func(e): return not e.emitting and not e.visible),"particle reset")
	check(game.get_node("Ambience")._flood_flow.volume_db==-80,"flow reset")
	check(ShoreRedSeaState.rise==0 and ShoreRedSeaState.rise_velocity==0 and p.forced_upflow==0,"cancel force cleanup")
	check(p.camera_immersion==0 and p.get_node("FirstPersonCamera").fov==69,"cancel optics/FOV")
	r._begin(); r._physics_process(18.49)
	check(r.recovery_count==0,"premature completion")
	r._physics_process(0.01)
	check(r.recovery_count==1 and r.completed,"18.5 s completion")
	r._physics_process(1.0)
	check(r.recovery_count==1,"duplicate completion")
	game._debug_respawn()
	check(r.phase=="aftermath" and p.get_node("FirstPersonCamera").fov==69,"aftermath FOV/session")
	print("WATER_RESPONSE_","FAIL" if failed else "PASS"," envelope=3701_samples mapping=124 completion=18.5s cancel=idempotent fov=69")
	await game._quit_cleanly(2 if failed else 0)
