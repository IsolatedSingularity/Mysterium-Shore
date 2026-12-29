extends "res://tests/integration/swim_exploration_test.gd"
var event_counts:Dictionary={}
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute("res://artifacts/qa")
	super._initialize()
func take(id:String) -> void:
	var organ=ocean.signals[id].node.get_node("LivingEye" if id=="amber" else "LivingBrain")
	organ.phase_event.connect(func(phase,_region,_strength):
		var key:String=id+":"+String(phase)
		event_counts[key]=int(event_counts.get(key,0))+1)
	# Facing rejection at the actual nearby test position.
	var camera:=player.get_node("FirstPersonCamera") as Camera3D
	var offset:Vector3=ocean.signals[id].node.global_position-camera.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)+PI;player._camera_pitch=0
	for i in 3:await physics_frame
	Input.action_press("interact");await physics_frame;await physics_frame;Input.action_release("interact")
	check(not ocean.signals[id].collected,"facing-away pickup accepted")
	await super.take(id)
	check(not organ.alive and not organ.is_processing() and not organ.is_physics_processing(),"collected organ continues visual work")
	check(event_counts.get(id+":pickup",0)==1 and event_counts.get(id+":cessation",0)==1,"pickup/cessation contract violated")

func after_swim_checks() -> void:
	# Reset after the existing continuous swim/return assertions, so the new
	# reset test does not invalidate the parent test's ocean-score precondition.
	var organ=ocean.signals.amber.node.get_node("LivingEye")
	var age_before:float=organ.age
	game._debug_respawn(false);game._debug_respawn(false)
	for i in 5:await physics_frame
	check(exploration._collected.size()==2 and ocean.signals.amber.collected and ocean.signals.green.collected,"reset erased session discoveries")
	check(not organ.is_visible_in_tree() and organ.age==age_before,"reset resurrected collected organ")
	check(game.get_node("ShoreRitual").age<0 and player.forced_upflow==0,"basic reset retained ritual force")
	print("PICKUP_FACING_RESET_EVENTS_", "FAIL" if failed else "PASS", "; existing coordinator invoked twice; no full ritual sweep")

func walk_to(target: Vector2) -> void:
	if target.is_equal_approx(Vector2(-25.5,28)):
		target=Vector2(ocean.signals.green.node.position.x+1.5,28)
	await super.walk_to(target)
