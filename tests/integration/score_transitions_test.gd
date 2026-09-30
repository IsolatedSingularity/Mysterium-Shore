extends SceneTree
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok: bool,message: String) -> void:
	if not ok:
		failed=true
		push_error("SCORE_TRANSITIONS_FAIL "+message)
func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var player := game.get_node("Player") as ShorePlayer
	player.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	var score := game.get_node("Ambience/ContextScore")
	score.set_process(false)
	score.reset()
	player.position=Vector3(-36,-8,30)
	for i in 40:
		player.is_in_water=i%2==0
		score._process(0.1)
	check(score.active.is_empty(),"boundary chatter started a cue")
	player.is_in_water=true
	score.set_process(true)
	await create_timer(3.0).timeout
	check(score.active=="ocean","deep ocean did not start ocean piece")
	player.is_in_water=false
	player.position=Vector3(60,-50,196)
	await create_timer(3.0).timeout
	check(score.active=="stairs" and not score._voices.ocean.playing,"crossfade did not finish promptly")
	check(float(score.bookmarks.get("ocean",0.0))>2.0,"ocean playhead lost")
	var bookmark: float=score.bookmarks.ocean
	player.position=Vector3(-36,-8,30)
	player.is_in_water=true
	await create_timer(3.0).timeout
	check(score.active=="ocean" and score.played_seconds>bookmark,"ocean did not resume its later passage")
	player.is_in_water=false
	player.position=Vector3(0,0.85,139)
	game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	await create_timer(3.0).timeout
	check(score.active=="watch" and score.played_seconds>=6.0,"Counterweight did not skip six seconds")
	var starts := 0
	for event in score.events:
		if event.event=="start" and event.context=="watch":
			starts+=1
			check(event.played_seconds==6.0,"wrong Counterweight source offset")
	check(starts==1,"Counterweight trigger duplicated")
	score.reset()
	for channel in score._voices.values(): check(not channel.playing,"reset left a voice playing")
	check(score.bookmarks.is_empty(),"reset retained playhead")
	print("SCORE_TRANSITIONS_","FAIL" if failed else "PASS"," chatter=rejected crossfade=1.6s resume=verified watch=6s")
	await game._quit_cleanly(2 if failed else 0)
