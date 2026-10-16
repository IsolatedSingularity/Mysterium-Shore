extends "res://tests/integration/old_b_integrated_preview.gd"
## Ordinary production movement, deliberately continues underneath the court.
func walk() -> void:
	player.position=abyss.route_point(0.735)+Vector3.UP*0.85;player.velocity=Vector3.ZERO
	for i in 30:await physics_frame
	var index := 473;var direction := 1;var airborne := 0;var complete := false;var frames := 0;var trace_rows := []
	for tick in 6000:
		var target: Vector3=abyss._route.route_points[index];var delta := target-player.position
		if Vector2(delta.x,delta.z).length()<0.65:
			if index==603 and direction==1:direction=-1
			elif index==473 and direction==-1:complete=true;break
			index+=direction
		player.rotation.y=atan2(-delta.x,-delta.z);player._camera_pitch=deg_to_rad(-10 if direction==1 else 10)
		Input.action_press("move_forward");await physics_frame
		if not player.is_on_floor():airborne+=1
		trace_rows.append({"tick":tick,"index":index,"direction":direction,"position":vec(player.position),"floor":player.is_on_floor()})
		if tick%4==0:await save("walk-%04d"%frames);frames+=1
	Input.action_release("move_forward")
	write_json("manifest.json",{"mode":OS.get_environment("OLD_B_MODE"),"frames":records,"trace":trace_rows,"complete":complete,"airborne_ticks":airborne,"protocol":"Production controller, one initial staging at t=.735, route tangent steering, constant -10/+10 pitch. No hero targeting or later relocation. Walk to index603 (t~.94) and return. OldB is the original noncolliding blockout; candidate has actual imported mesh collision. Not a human-operated or full-route certification.","fps":15,"fixed_fps":60})
	print("INTEGRATED_WALK ",OS.get_environment("OLD_B_MODE")," complete=",complete," airborne=",airborne," frames=",frames)
	await game._quit_cleanly(0 if complete and airborne==0 else 2)
