extends RefCounted
## Audio follows measured rig effort. Phrase clocks belong to each head.
var gain := PackedFloat32Array([0,0,0,0,0,0,0,0])
var cooldown := Vector2.ZERO
var last_transition := Vector2i(-1,-1)
var phrases := Vector2i.ZERO

func update(dt: float, motion: RefCounted, eye: Vector3, origins: Array[Vector3], sources: Array[AudioStreamPlayer3D]) -> void:
	for h in 2:
		var mind=motion.minds.heads[h]
		var emerged: float=1.0 if h==0 else smoothstep(0.79,0.98,motion.growth)
		cooldown[h]=maxf(0,cooldown[h]-dt)
		var effort: float=motion.effort[h]
		var black: bool=mind.optical==mind.BLACK
		var new_action: bool=mind.transitions!=last_transition[h]
		var vocal_event: bool=(new_action and effort>0.12) or motion.braking[h]>0.10 or motion.release_effort[h]>0.08 or effort>0.3
		if motion.active and emerged>0.95 and cooldown[h]<=0 and vocal_event:
			var role := 3 if mind.optical==mind.STATIC and h==1 else 2
			if not sources[h*4+role].playing:
				sources[h*4+role].play(); phrases[h]+=1
				cooldown[h]=(4.8 if h==0 else 6.3)+float(phrases[h]%3)*0.7
		last_transition[h]=mind.transitions
		for role in 4:
			var index := h*4+role
			var source := sources[index]
			source.global_position=eye+(origins[h]-eye).normalized()*70.0
			var target := 0.0
			if motion.active and emerged>0:
				match role:
					0: target=(0.055 if black else 0.25)+effort*0.25
					1: target=effort*0.95
					2: target=0.18+effort*0.9 if source.playing else 0.0
					3: target=(0.10+effort*0.45) if source.playing else 0.0
				target*=emerged
			gain[index]=lerpf(gain[index],target,1-exp(-dt*(5.0 if target>gain[index] else 3.5)))
			if role<2 and gain[index]>0.008 and not source.playing: source.play()
			source.volume_db=linear_to_db(maxf(0.0001,gain[index]))+[-2.0,-1.0,-3.0,-7.0][role]
			source.pitch_scale=lerpf(source.pitch_scale,0.94+effort*0.12,1-exp(-dt*2.0))
			if not motion.active or (role<2 and gain[index]<0.004): source.stop()

func telemetry() -> Dictionary:
	return {"gains":Array(gain),"phrases":[phrases.x,phrases.y],"cooldown":[cooldown.x,cooldown.y]}
