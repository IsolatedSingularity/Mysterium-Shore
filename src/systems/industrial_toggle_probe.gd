extends Node
## Opt-in packaged verification. Survives scene reload; never runs in normal play.
var records: Array=[]
var failed := false

func _ready() -> void: run.call_deferred()

func _key(code: Key,echo := false) -> void:
	var event := InputEventKey.new(); event.physical_keycode=code; event.pressed=true; event.echo=echo
	Input.parse_input_event(event)
	event=InputEventKey.new(); event.physical_keycode=code; event.pressed=false
	Input.parse_input_event(event)

func run() -> void:
	var tree := get_tree()
	var expected_counts := Vector2i.ZERO
	var expected_effects: Array=[]
	for state in [false,true,false,true]:
		for i in 45: await tree.physics_frame
		var game=tree.current_scene
		var ritual=game.get_node("ShoreRitual")
		var tower=game.get_node("ShoreWorld/LighthouseLandmark")
		var player=game.get_node("Player")
		var counts := Vector2i(game.find_children("*","AudioStreamPlayer3D",true,false).size(),AudioServer.bus_count)
		if records.is_empty(): expected_counts=counts
		var effects := []
		for bus in AudioServer.bus_count: effects.append(AudioServer.get_bus_effect_count(bus))
		if records.is_empty(): expected_effects=effects.duplicate()
		var ok: bool=ritual.completed==state and tower.persistent_red==state and tower.aftermath_motion.active==state
		ok=ok and tower.hydra.visible==state and tower._aftermath.visible==state
		ok=ok and (tower.aftermath_motion.growth==1.0 if state else tower.aftermath_motion.growth==0.0)
		ok=ok and player.position.distance_to(player._spawn_position)<0.5 and player.is_on_floor()
		ok=ok and player.is_physics_processing() and not game._is_respawning and game._fade_rect.color.a==0.0
		ok=ok and ShoreRedSeaState.rise==0 and ShoreRedSeaState.rise_velocity==0 and ShoreRedSeaState.agitation==0
		ok=ok and player.forced_upflow==0 and ritual.age<0 and counts==expected_counts
		ok=ok and effects==expected_effects and game.get_node("ShoreExploration")._collected.is_empty()
		ok=ok and game.get_node("IndustrialAcoustics").sources.size()==14
		ok=ok and tower._aftermath._towers.size()==8 and tower.hydra.members.size()==5
		var before: int=game.get_instance_id()
		_key(KEY_L,true)
		for i in 3: await tree.physics_frame
		ok=ok and tree.current_scene.get_instance_id()==before
		for code in [KEY_P,KEY_R]:
			_key(code)
			for i in 3: await tree.physics_frame
			ok=ok and ritual.completed==state and player.forced_upflow==0
		records.append({"aftermath":state,"pass":ok,"audio_sources":counts.x,"buses":counts.y,"growth":tower.aftermath_motion.growth,"horizon_visible":tower._aftermath.visible,"position":str(player.position),"echo_ignored":tree.current_scene.get_instance_id()==before})
		failed=failed or not ok
		print("TOGGLE_STATE ",JSON.stringify(records[-1]))
		if records.size()<4:
			# Contaminate temporary ritual state before reload to prove cleanup.
			game.get_node("ShoreExploration")._collected.append("developer_probe")
			if not state: ritual._begin(); ritual.age=8.0
			ShoreRedSeaState.rise=12; ShoreRedSeaState.agitation=1; player.forced_upflow=4
			_key(KEY_L)
	var output := OS.get_environment("SHORE_TOGGLE_OUT")
	if not output.is_empty():
		var file := FileAccess.open(output,FileAccess.WRITE)
		file.store_string(JSON.stringify({"passed":not failed,"states":records,"input":"Input.parse_input_event physical L/P/R and echo; packaged production handlers"},"  "))
	print("INDUSTRIAL_TOGGLE_","FAIL" if failed else "PASS")
	await tree.current_scene._quit_cleanly(2 if failed else 0)
