extends RefCounted
## Aftermath-only anatomical attention and lantern material binding.
## A rigid crown can refuse a target. The beam never hides that refusal.
static func solve(motion: RefCounted, head: int, seat: Basis, origin: Vector3, target: Vector3) -> Basis:
	var mind=motion.minds
	var ray := (target-origin).normalized()
	var player_ray := ray
	var controller= mind.heads[head]
	motion.crown_origins[head]=origin
	# Rotate a real nominal-space bearing by an authored angular sector. This
	# selects a different direction, not a tiny offset beside a distant player.
	if controller.attention_kind=="other" and not mind.locked:
		ray=(motion.crown_origins[1-head]-origin).normalized()
	elif controller.attention_kind=="elsewhere" and not mind.locked:
		ray=Basis(Vector3.UP,controller.attention_angles.x)*ray
		var right := ray.cross(Vector3.UP).normalized()
		ray=Basis(right,controller.attention_angles.y)*ray
	var local := seat.inverse()*ray
	var yaw := atan2(-local.x,-local.z)
	var pitch := asin(clampf(local.y,-1,1))
	controller.unclamped_crown=Vector2(yaw,pitch)
	controller.pitch_residual=pitch-clampf(pitch,deg_to_rad(-12),deg_to_rad(12))
	var yaw_limit := deg_to_rad(42.0 if head==0 else 50.0)
	# Residual is fed back into the connected body, not hidden in the beam.
	# Leave margin inside the crown stops so fixation can settle without saturation.
	controller.aim_residual=Vector2(yaw-clampf(yaw,deg_to_rad(-28),deg_to_rad(28)),pitch-clampf(pitch,deg_to_rad(-8),deg_to_rad(8)))
	if mind.optics[head]!=mind.BLACK or mind.locked:
		mind.crown_goal[head]=Vector2(clampf(yaw,-yaw_limit,yaw_limit),clampf(pitch,deg_to_rad(-12),deg_to_rad(12)))
	var angles: Vector2=mind.crown_angles[head]
	# Bound spring overshoot at the actual seat, rather than demanding exact gaze.
	angles.x=clampf(angles.x,-yaw_limit,yaw_limit); angles.y=clampf(angles.y,deg_to_rad(-12),deg_to_rad(12))
	var result := (seat*Basis(Vector3.UP,angles.x)*Basis(Vector3.RIGHT,angles.y)).orthonormalized()
	mind.gaze_error[head]=(-result.z).angle_to(ray)
	motion.looking_at_other[head]=maxf(0,(-result.z).dot((motion.crown_origins[1-head]-origin).normalized()))
	mind.observed[head]=mind.player_forward.dot(-player_ray)
	return result

static func color(motion: RefCounted, head: int) -> Color:
	return Color("ff1204") if motion.minds.optics[head]==1 else Color("d9eaff")

static func apply_lantern(material: ShaderMaterial, motion: RefCounted, head: int) -> void:
	material.set_shader_parameter("lantern_state",motion.minds.optics[head])
	material.set_shader_parameter("static_amount",1.0 if motion.minds.optics[head]==0 else 0.0)
	material.set_shader_parameter("signal_tick",float(motion.signal_tick)+head*7.0)
	material.set_shader_parameter("light_level",motion.head_light[head])
