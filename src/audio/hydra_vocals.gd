extends RefCounted
## Fixed-step vocal intentions are realized against measured effort and load.
## Each head owns onset, interruption and silence. No audio timer chooses actions.
var gain := PackedFloat32Array([0,0,0,0,0,0,0,0])
var cooldown := Vector2.ZERO
var last_transition := Vector2i(-1,-1)
var phrases := Vector2i.ZERO
var interruptions := Vector2i.ZERO
var heard_serial := Vector2i.ZERO
var active_role := Vector2i(-1,-1)
var active_age := Vector2.ZERO
var onset_motion := Vector2.ZERO
var events: Array=[]

func update(dt: float, motion: RefCounted, eye: Vector3, origins: Array[Vector3], sources: Array[AudioStreamPlayer3D]) -> void:
	# Snapshot actual audible phrases, so update order cannot decide who yields.
	var sounding := [active_role.x>=2 and gain[active_role.x]>0.04,active_role.y>=6 and gain[active_role.y]>0.04]
	for h in 2:
		var mind=motion.minds.heads[h]
		var emerged: float=1.0 if h==0 else smoothstep(0.79,0.98,motion.growth)
		cooldown[h]=maxf(0,cooldown[h]-dt); active_age[h]+=dt
		var effort: float=motion.effort[h]
		var black: bool=mind.optical==mind.BLACK
		var yields: bool=h==1 and sounding[0] and mind.resentment<0.55
		var requested: bool=mind.vocal_serial!=heard_serial[h] and mind.vocal_age>0.25
		var physical: bool=effort>0.09 or motion.held_tension[h]>0.12
		if requested and motion.active and emerged>0.95 and physical and not black and not yields and cooldown[h]<=0:
			var role := 3 if mind.vocal_intent in ["cry","protest","threat"] else 2
			var index := h*4+role
			heard_serial[h]=mind.vocal_serial
			if active_role[h]>=0: sources[active_role[h]].stop()
			active_role[h]=index; active_age[h]=0; onset_motion[h]=effort
			sources[index].play(); phrases[h]+=1
			cooldown[h]=5.5 if h==0 else 7.0
			events.append({"time":motion.age,"head":h,"kind":"onset","intent":mind.vocal_intent,"serial":mind.vocal_serial,"effort":effort,"load":motion.held_tension[h]})
		# No stale cry may appear after its intended physical episode has ended.
		if mind.vocal_age>mind.vocal_duration: heard_serial[h]=mind.vocal_serial
		var interrupted: bool=black or yields
		for role in 4:
			var index := h*4+role
			var source := sources[index]
			source.global_position=eye+(origins[h]-eye).normalized()*70.0
			var target := 0.0
			if motion.active and emerged>0 and not interrupted:
				match role:
					0: target=(0.07 if h==0 else 0.05)*maxf(0,mind.breathing(0)*2.0)+effort*0.08
					1: target=maxf(0,motion.held_tension[h]-0.10)*0.55+effort*0.28
					2,3:
						if active_role[h]==index and source.playing:
							var end: float=mind.vocal_duration
							var envelope := 1.0-smoothstep(end*0.65,end,active_age[h])
							target=envelope*(0.28+effort*0.65+motion.braking[h]*0.15)
				target*=emerged
			gain[index]=lerpf(gain[index],target,1-exp(-dt*(4.5 if target>gain[index] else 5.5)))
			if role<2 and gain[index]>0.008 and not source.playing: source.play()
			source.volume_db=linear_to_db(maxf(0.0001,gain[index]))+[-2.0,-1.0,-1.0,-2.0][role]
			# Distinct registers, with effort opening the throat and strain dragging it.
			var pitch: float=(0.83 if h==0 else 1.04)+effort*0.16-motion.held_tension[h]*0.08
			source.pitch_scale=lerpf(source.pitch_scale,pitch,1-exp(-dt*2.0))
			source.attenuation_filter_cutoff_hz=lerpf(1100.0 if h==0 else 1650.0,2800.0,effort)
			if gain[index]<0.004 or not motion.active:
				if active_role[h]==index:
					if interrupted: interruptions[h]+=1
					events.append({"time":motion.age,"head":h,"kind":"interrupted" if interrupted else "release","intent":mind.vocal_intent})
					active_role[h]=-1
				source.stop()
		last_transition[h]=mind.transitions
		# Only a source that actually started and reached audible gain is sensed.
		motion.audible_strength[h]=maxf(gain[h*4+2],gain[h*4+3])
		if active_role[h]>=0 and motion.audible_strength[h]>0.04:
			motion.audible_serial[h]=phrases[h]
	# Retain a bounded event history in live play; capture traces preserve earlier events.
	while events.size()>24: events.pop_front()

func telemetry() -> Dictionary:
	return {"gains":Array(gain),"phrases":[phrases.x,phrases.y],"cooldown":[cooldown.x,cooldown.y],"interruptions":[interruptions.x,interruptions.y],"active_role":[active_role.x,active_role.y],"events":events.duplicate(true)}
