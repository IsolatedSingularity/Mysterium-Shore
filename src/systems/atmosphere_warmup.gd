extends Node
## Owns a bounded startup transaction. Gameplay is disabled before its children
## are built; only this loader runs. Player/world clocks remain frozen.
## Reuse startup particle instances: constructing copies consumes global RNG.
signal completed(success: bool)
var game: Node3D
var previous_mode: ProcessMode
var finished := false
var phase := "attach"
var report := {"views":[], "effects":[], "success":false}
var _started := 0
var _layer: CanvasLayer
var _camera: Camera3D
var _eye: Camera3D
var _samples: Array[Node3D] = []
var _particles: Array[Dictionary] = []
var _lights: Array[Dictionary] = []

func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	_started=Time.get_ticks_msec()
	_run.call_deferred()

func _process(_delta: float) -> void:
	if not finished and Time.get_ticks_msec()-_started>30000:
		_finish(false,"startup exceeded 30 seconds")

func cancel() -> void:
	_finish(false,"cancelled")

func _run() -> void:
	if finished: return
	if DisplayServer.get_name()=="headless":
		_finish(true,"headless: no render warmup");return
	_eye=game.get_node_or_null("Player/FirstPersonCamera") as Camera3D
	if _eye==null:
		_finish(false,"missing gameplay camera");return
	_layer=CanvasLayer.new();_layer.name="AtmosphereLoadingCover";_layer.layer=120
	add_child(_layer)
	var cover := ColorRect.new();cover.color=Color("090e13")
	_layer.add_child(cover);cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var label := Label.new();label.text="MYSTERIUM SHORE"
	label.position=Vector2(24,24);label.modulate=Color(0.55,0.63,0.68);cover.add_child(label)
	# The cover must actually reach the renderer before a warmup camera is current.
	await RenderingServer.frame_post_draw
	if finished: return
	if not cover.is_visible_in_tree() or cover.size.x<=0 or cover.size.y<=0:
		_finish(false,"loading cover has no visible area");return
	report["cover_size"]=str(cover.size)
	_camera=Camera3D.new();_camera.name="AtmosphereWarmupCamera"
	_camera.fov=_eye.fov;_camera.near=_eye.near;_camera.far=_eye.far
	add_child(_camera);_camera.make_current()
	var weather=game.get_node("WeatherDirector")
	# These are newly built, paused startup emitters, not live gameplay effects.
	# Warm their actual renderer resources and retain the authored seed/settings.
	# GPUParticles3D.new()/duplicate() calls Math::rand() in Godot 4.7.1.
	for source in [weather._rain_particles,weather._motes]:
		_particles.append({"node":source,"transform":source.transform,"mode":source.process_mode,"preprocess":source.preprocess,"ratio":source.amount_ratio,"emitting":source.emitting})
		source.process_mode=Node.PROCESS_MODE_ALWAYS
		source.preprocess=0.0;source.amount_ratio=1.0;source.emitting=true
		source.request_particles_process(minf(source.lifetime,1.0))
		report.effects.append({"kind":"particles","name":str(source.name),"amount":source.amount,"reused":true})
	for source in [weather._impacts,weather._strikes]:
		var copy := MultiMeshInstance3D.new()
		copy.multimesh=source.multimesh.duplicate()
		copy.multimesh.visible_instance_count=2
		for i in 2:
			copy.multimesh.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(i*0.3,0,0)))
			copy.multimesh.set_instance_custom_data(i,Color(-0.3,0.1,0.8,1.0) if source==weather._impacts else Color(-0.1,0.22,0.8,1.0))
		copy.cast_shadow=source.cast_shadow
		add_child(copy);_samples.append(copy)
		report.effects.append({"kind":"multimesh","name":str(source.name),"visible_instances":2})
	var world=game.get_node("ShoreWorld")
	var trail=world.get_node("Terrain/HillMaintenanceSteps")
	var gallery=world.get_node("Abyss/DescentRoute")
	var poses: Array[Vector3]=[_eye.global_position,Vector3(world.road_center(-14),2.3,-14),Vector3(-20,-0.5,28),Vector3(-30,-4.5,28),Vector3(-74,-1.5,54),Vector3(60,-112.2,245),Vector3(51,-116,241),trail.route[2]+Vector3.UP*2,trail.route[-2]+Vector3.UP*2,Vector3(world.road_center(139),2.3,139),gallery.route_points[gallery.route_points.size()/2]+Vector3.UP*2]
	phase="render"
	for at in poses:
		_camera.position=at
		for yaw in [0.0,PI*0.5,PI,PI*1.5]:
			_camera.rotation=Vector3(-0.15,yaw,0)
			for sample in _samples:
				sample.global_position=at-_camera.global_basis.z*3.0
			for saved in _particles:
				saved.node.global_position=at-_camera.global_basis.z*3.0
			var start := Time.get_ticks_usec()
			for i in 2:
				await RenderingServer.frame_post_draw
				if finished:return
			report.views.append({"position":str(at),"yaw":yaw,"ms":(Time.get_ticks_usec()-start)/1000.0,"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)})
	await _prime_acquired_light(world)
	if finished:return
	phase="restore"
	_restore_lights()
	_eye.make_current()
	_camera.queue_free();_camera=null
	for sample in _samples: sample.queue_free()
	_samples.clear()
	_restore_particles()
	# Complete one restored gameplay-camera draw while the cover still exists.
	await RenderingServer.frame_post_draw
	if finished:return
	_finish(true,"rendered real scene and effect instances")

func _prime_acquired_light(world: Node3D) -> void:
	phase="lighting"
	# Retained lower-entry/gallery/dry-return spikes occur with the acquired
	# beacon. Gameplay is frozen above, so its zero-energy startup state never
	# exercises that light/shadow path. Only these measured views are added.
	var lighthouse=world.get_node("LighthouseLandmark")
	var beacon: SpotLight3D=lighthouse._contact_light
	var sun: DirectionalLight3D=game._moonlight
	for light in [beacon,sun]:
		_lights.append({"node":light,"transform":light.transform,"energy":light.light_energy,"visible":light.visible})
	# This is the exact orientation used by main._process during gameplay.
	sun.look_at(Vector3(9000,-4000,3500))
	beacon.visible=true;beacon.light_energy=1.25
	var poses := [Vector3(79.0692,-107.485,226.0553),Vector3(74.8513,-109.178,234.1934),Vector3(66.9174,-110.560,249.1199),Vector3(57.6359,-23.370,212.2069),Vector3(56.6357,-17.971,187.4464)]
	var yaws := [2.696,2.643,1.092,-0.25,0.36]
	for i in poses.size():
		_camera.position=poses[i];_camera.rotation=Vector3(0,yaws[i],0)
		var observing: Vector3=(poses[i]-lighthouse._watch_origin.global_position).normalized()
		beacon.global_position=poses[i]-observing*65.0
		beacon.look_at(poses[i],Vector3.FORWARD if absf(observing.y)>0.98 else Vector3.UP)
		var start:=Time.get_ticks_usec()
		for frame in 2:
			await RenderingServer.frame_post_draw
			if finished:return
		report.views.append({"kind":"acquired_beacon","position":str(poses[i]),"yaw":yaws[i],"ms":(Time.get_ticks_usec()-start)/1000.0,"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)})

func _restore_lights() -> void:
	for saved in _lights:
		if is_instance_valid(saved.node):
			saved.node.transform=saved.transform;saved.node.light_energy=saved.energy;saved.node.visible=saved.visible
	_lights.clear()

func _restore_particles() -> void:
	for saved in _particles:
		var particle := saved.node as GPUParticles3D
		if not is_instance_valid(particle):continue
		particle.transform=saved.transform
		particle.preprocess=saved.preprocess;particle.amount_ratio=saved.ratio
		# Reset only the never-played startup simulation. keep_seed avoids a second
		# global RNG draw and restores the original authored pre-roll on first use.
		particle.restart(true)
		particle.emitting=saved.emitting;particle.process_mode=saved.mode
	_particles.clear()

func _finish(success: bool, reason: String) -> void:
	if finished:return
	finished=true
	if is_instance_valid(_eye):_eye.make_current()
	if is_instance_valid(_camera):_camera.queue_free()
	for sample in _samples:
		if is_instance_valid(sample):sample.queue_free()
	_samples.clear()
	_restore_particles()
	_restore_lights()
	if is_instance_valid(_layer):_layer.free()
	report["success"]=success;report["reason"]=reason
	report["duration_ms"]=Time.get_ticks_msec()-_started
	if is_instance_valid(game):
		game.process_mode=previous_mode
		for saved in game._startup_audio:
			if is_instance_valid(saved[0]):saved[0].stream_paused=saved[1]
		game._startup_audio.clear()
	print("R4B_STARTUP ",JSON.stringify(report))
	completed.emit(success)
	queue_free()
