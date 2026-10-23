extends SceneTree
var game: Node3D
var result: Dictionary = {}
func _initialize() -> void: run.call_deferred()
func run() -> void:
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready: await process_frame
	var player=game.get_node("Player");player._automated_input=true;player.set_physics_process(false)
	var ocean=game.get_node("ShoreWorld/Ocean")
	var brain=ocean.signals.green.node.get_node("LivingBrain")
	var eye=ocean.signals.amber.node.get_node("LivingEye")
	brain._process(0)
	brain.set_process(false);eye.set_process(false)
	var terrain=game.get_node("ShoreWorld/Terrain")
	var fit=JSON.parse_string(FileAccess.get_file_as_string("res://artifacts/r5a-final/brain-contact-fit.json"))
	assert(brain.global_position.distance_to(Vector3(fit.anchor[0],fit.anchor[1],fit.anchor[2]))<.00001)
	var brain_low:float=fit.rest_and_max_morphs[0].lowest_y
	var fitted_point=fit.rest_and_max_morphs[0].contact
	assert(absf(terrain.ground.height(fitted_point[0],fitted_point[2])-(fitted_point[1]-.004))<.00001,"Actual terrain differs from fitted triangles")
	result["brain"]=fit
	# Sample all allowed gaze extrema and attachment deformation against actual seat/hull.
	var min_seat:=INF;var min_hull:=INF;var min_passenger:=INF
	var envelope:=AABB();var first:=true
	for pitch in [-.22,0.0,.22]:
		for yaw in [-.40,0.0,.40]:
			eye.globe.quaternion=Quaternion.from_euler(Vector3(pitch,yaw,0))
			for mesh:MeshInstance3D in eye.model.find_children("*","MeshInstance3D",true,false):
				for surface in mesh.mesh.get_surface_count():
					var vertices:PackedVector3Array=mesh.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
					var variants:Array=[vertices]
					for shape in mesh.mesh.surface_get_blend_shape_arrays(surface):variants.append(shape[Mesh.ARRAY_VERTEX])
					for variant in variants:
						for vertex_index in variant.size():
							var vertex:Vector3=variant[vertex_index]
							var rest:Vector3=vertices[vertex_index]
							var v:=vertex
							if "Optic" in mesh.name:
								var weight:=smoothstep(-.87,-.55,rest.z)*smoothstep(-.48,-.12,rest.y)
								v=v.lerp(Basis(eye.globe.quaternion)*v,weight)
							var p:Vector3=ocean._boat.to_local(mesh.to_global(v))
							if first:envelope=AABB(p,Vector3.ZERO);first=false
							else:envelope=envelope.expand(p)
							if absf(p.x)<.825 and absf(p.z+1.25)<.165:min_seat=minf(min_seat,p.y-.31)
							# Hull/cockpit section interpolation matches motor_launch builder.
							var width:=0.0
							var sections=ocean._boat.SECTIONS
							for section in sections.size()-1:
								if p.z>=sections[section].x and p.z<=sections[section+1].x:
									width=lerpf(sections[section].y,sections[section+1].y,inverse_lerp(sections[section].x,sections[section+1].x,p.z))
							var hull_x:=width*.67+(p.y+.06)/.55*(width*.33-.045)
							if p.y<.55:min_hull=minf(min_hull,hull_x-absf(p.x))
							# Conservative occupied passenger envelope including existing jitter.
							min_passenger=minf(min_passenger,(-.25)-p.z)
	assert(min_seat>=0 and min_hull>=0 and min_passenger>=0,"Eye envelope intersects tested boat/passenger surfaces")
	result["eye"]={"anchor":str(ocean.signals.amber.node.position),"boat_space_bounds":str(envelope),"seat_gap_min_m":min_seat,"inner_hull_margin_min_m":min_hull,"passenger_fore_envelope_margin_m":min_passenger}
	var wave_low:=INF;var wave_high:=-INF;var low_time:=0.0;var high_time:=0.0
	for frame in 3600:
		ocean._clock=float(frame)/60.0;ocean._boat._physics_process(0)
		var h:float=ocean.surface_height(brain.global_position)
		wave_low=minf(wave_low,h);wave_high=maxf(wave_high,h)
		if ocean._boat.position.y<float(result.get("boat_low",INF)):result.boat_low=ocean._boat.position.y;low_time=ocean._clock
		if ocean._boat.position.y>float(result.get("boat_high",-INF)):result.boat_high=ocean._boat.position.y;high_time=ocean._clock
	assert(brain_low>wave_high,"Brain base below sampled crest")
	result["sea"]={"brain_site_min":wave_low,"brain_site_max":wave_high,"brain_bottom_above_max_wave_m":brain_low-wave_high,"boat_low_time":low_time,"boat_high_time":high_time,"window_seconds":60}
	result["presentation"]={"control_strip_absent":game.find_child("ControlHint",true,false)==null,"road_spike_a_absent":game.find_child("RoadSpikeA",true,false)==null,"road_spike_b_absent":game.find_child("RoadSpikeB",true,false)==null,"breakdown_spike_preserved":game.find_child("BreakdownRoadSpike",true,false)!=null,"green_label":ocean.signals.green.label,"amber_label":ocean.signals.amber.label}
	FileAccess.open("res://artifacts/r5a-final/contact-final.json",FileAccess.WRITE).store_string(JSON.stringify(result,"  "))
	print("CONTACT_SURVEY ",JSON.stringify(result))
	await game._quit_cleanly(0)
