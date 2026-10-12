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
	check(ShoreExperience.RITUAL_SECONDS==37 and last==24,"37 s / 24 m preserved")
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
	check(absf(game.get_node("ShoreWorld/LighthouseLandmark").finale_pressure-lerpf(0.3,1.0,smoothstep(4.0*37/42,34.0*37/42,8)))<0.000001,"lighthouse dramatic timing changed")
	game._debug_respawn(); game._debug_respawn()
	check(ShoreRedSeaState.rise==0 and ShoreRedSeaState.rise_velocity==0 and p.forced_upflow==0,"cancel force cleanup")
	check(p.camera_immersion==0 and p.get_node("FirstPersonCamera").fov==69,"cancel optics/FOV")
	r._begin(); r._physics_process(36.99)
	check(r.recovery_count==0,"premature completion")
	r._physics_process(0.01)
	check(r.recovery_count==1 and r.completed,"37 s completion")
	r._physics_process(1.0)
	check(r.recovery_count==1,"duplicate completion")
	game._debug_respawn()
	check(r.phase=="aftermath" and p.get_node("FirstPersonCamera").fov==69,"aftermath FOV/session")
	print("WATER_RESPONSE_","FAIL" if failed else "PASS"," envelope=3701_samples mapping=124 completion=37s cancel=idempotent fov=69")
	await game._quit_cleanly(2 if failed else 0)
