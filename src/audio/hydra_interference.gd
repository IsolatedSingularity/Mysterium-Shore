extends RefCounted
## Ambience owns routing and update order. One event clock drives each lamp,
## contraction and spatial sound; no independently scheduled audio episodes.
var sources: Array[AudioStreamPlayer3D]=[]
var active := [false,false]
var transitions := Vector2i.ZERO
var gain := Vector2.ZERO

func build(owner: Node3D) -> void:
	for h in 2:
		var source := AudioStreamPlayer3D.new()
		source.name="HydraInterference%d"%h
		source.stream=load("res://assets/audio/aftermath/hydra_static.wav").duplicate()
		source.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		source.stream.loop_end=roundi(source.stream.get_length()*source.stream.mix_rate)
		source.bus="Hollow"; source.volume_db=-80; source.max_db=-10
		source.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
		source.panning_strength=0.85; source.attenuation_filter_cutoff_hz=11000
		owner.add_child(source); sources.append(source)

func update(dt: float, motion: RefCounted, eye: Vector3, origins: Array[Vector3]) -> void:
	for h in 2:
		var source := sources[h]
		var emerged: bool= h==0 or motion.growth>0.92
		var on: bool=motion.active and emerged and motion.minds.optics[h]==0
		if on!=active[h]:
			active[h]=on; transitions[h]+=1
			if on: source.play(0.0 if h==0 else 3.1)
		source.global_position=eye+(origins[h]-eye).normalized()*70.0
		gain[h]=move_toward(gain[h],motion.static_envelope[h] if on else 0.0,dt*(55.0 if on else 12.0))
		source.volume_db=-18.0+linear_to_db(maxf(0.0001,gain[h]))
		if not on and gain[h]<=0.0: source.stop()

func telemetry() -> Array:
	var result := []
	for h in 2:
		result.append({"active":active[h],"playing":sources[h].playing,"db":sources[h].volume_db,"events":transitions[h],"bus":sources[h].bus})
	return result

