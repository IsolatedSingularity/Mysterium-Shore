extends SceneTree
## Counterfactual sensory checks and bounded, untuned two-seed observations.
const Mind = preload("res://src/world/lighthouse_mind.gd")
const Rig = preload("res://src/world/lighthouse_aftermath.gd")
var failures := []
var checks := 0
func check(ok: bool, why: String) -> void:
	checks+=1
	if not ok: failures.append(why); push_error(why)
func _initialize() -> void:
	var listener=Mind.new(); var control=Mind.new()
	for m in [listener,control]: m.configure(false,8630); m.enter("search",30)
	listener.senses={"motion":0.8,"distress":0.7,"strain":0.3,"voice":1,"voice_strength":0.4}
	for i in 60:
		for m in [listener,control]: m.tick(1.0/120.0,0,Vector3.ZERO,0,false)
	check(listener.reaction_count==0,"observation has no instant choreographed response")
	for i in 660:
		for m in [listener,control]: m.tick(1.0/120.0,0,Vector3.ZERO,0,false)
	check(listener.reaction_count>0 and control.reaction_count==0,"observed body causes a response absent in matched isolated mind")
	check(listener.state!=control.state,"sensory response changes actual intention")
	var remembered: float=listener.threat
	listener.senses={"motion":0.0,"distress":0.0,"strain":0.0}
	for i in 120: listener.tick(1.0/120.0,0,Vector3.ZERO,0,false)
	check(listener.threat>remembered*0.8 and listener.threat<remembered,"threat outlives stimulus and decays")
	var arrested=Mind.new(); arrested.configure(false,8630); arrested.enter("arrest",20)
	arrested.senses={"motion":1.0,"distress":1.0,"strain":1.0}
	for i in 720: arrested.tick(1.0/120.0,0,Vector3.ZERO,0,false)
	check(arrested.state=="arrest" and arrested.trajectory(3,4)==Vector2.ZERO,"BLACK refuses self-directed interruption while remembering distress")
	var phrases := []
	for action in ["snap","recoil","escape","distress"]:
		var m=Mind.new(); m.configure(true,91); m.enter(action,8)
		var samples := []
		for age in [0.5,1.5,2.5,4.0,5.5,7.0]: m.age=age; samples.append(m.trajectory(6,7))
		phrases.append(samples)
	for i in phrases.size():
		for j in range(i+1,phrases.size()): check(phrases[i]!=phrases[j],"different actions have different temporal structures")
	var runs := []
	for sequence_seed in [711,1907]:
		var r=Rig.new(); r.begin(sequence_seed,true)
		var actions := [{},{}]; var causes := [{},{}]; var mixed := 0.0; var rows := []
		var transitions := Vector2i.ZERO
		for tick in 10800:
			if tick==456: r.begin_growth(5.2)
			# Same bounded movement input for both seeds; no desired states injected.
			r.minds.speed=2.5 if tick in range(4800,5400) else 0.0
			r.advance(1.0/120.0)
			if r.performance_stage!="living": continue
			if 0 in [r.minds.optics.x,r.minds.optics.y] and 2 in [r.minds.optics.x,r.minds.optics.y]: mixed+=1.0/120.0
			for h in 2:
				var m=r.minds.heads[h]; actions[h][m.state]=true
				if m.transitions!=transitions[h]:
					rows.append({"time":r.age,"head":h,"state":m.state,"cause":m.decision_cause,"senses":m.senses.duplicate()})
					causes[h][m.decision_cause]=int(causes[h].get(m.decision_cause,0))+1
				transitions[h]=m.transitions
		for h in 2: check(actions[h].size()>=3,"multiple natural actions head %d seed %d"%[h,sequence_seed])
		check(r.minds.heads[0].reaction_count+r.minds.heads[1].reaction_count>=2,"multiple emergent causal responses seed "+str(sequence_seed))
		runs.append({"seed":sequence_seed,"actions":actions,"causes":causes,"static_black_seconds":mixed,"transitions":rows,"final":r.telemetry()})
	var out := "res://artifacts/qa/hydra-v6"
	DirAccess.make_dir_recursive_absolute(out)
	var f=FileAccess.open(out+"/duet.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":failures.is_empty(),"checks":checks,"failures":failures,"runs":runs,"scope":"Controller evidence only. No renderer or listening claim. Fixed sensory inputs; actual audio onsets are external observations."},"  "))
	print("DUET_","PASS" if failures.is_empty() else "FAIL"," checks=",checks," failures=",failures)
	quit(0 if failures.is_empty() else 2)
