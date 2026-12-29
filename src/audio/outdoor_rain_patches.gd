extends RefCounted
## Outdoor rain. Collision metadata owns material identity; geometry
## owns source position. Camera yaw never participates in discovery or exposure.
const CAP := 12
const CELL := 3.0
const RANGE := 12.0
const SOURCES := {"asphalt":"res://assets/audio/weather/outdoor/road-detail.wav",
	"rock":"res://assets/audio/weather/outdoor/road-detail.wav",
	"metal":"res://assets/audio/weather/materials/metal.ogg",
	"wood":"res://assets/audio/weather/materials/wood.ogg",
	"water":"res://assets/audio/weather/outdoor/water-detail.wav"}
const MATERIAL_CAP := {"asphalt":4,"rock":3,"metal":3,"wood":3,"water":3}
const GAINS := {"asphalt":-8.0,"rock":-11.0,"metal":-13.0,"wood":-16.0,"water":-15.0}
var slots: Array[Dictionary]=[]
var queries_last_tick := 0
var queries_total := 0
var max_queries := 0
var physics_usec := 0
var _director: Node3D
var _metals: Array[Node3D]=[]
var _ocean: Node3D
var _pools: Node3D
var _queue: Array[Dictionary]=[]
var _scan_age := 1.0
var _query_age := 1.0
var _cursor := 0
var _attempted: Dictionary={}

func build(director: Node3D) -> void:
	_director=director
	var world := director.get_parent().get_node("ShoreWorld")
	_ocean=world.get_node_or_null("Ocean")
	for body in world.find_children("*","PhysicsBody3D",true,false):
		if body.get_meta("footstep_surface","") in ["metal","wood"]: _metals.append(body)
	for i in CAP:
		var voice := AudioStreamPlayer3D.new()
		voice.name="RainPatch%d"%i
		voice.bus="RainContacts"
		voice.volume_db=-80.0
		voice.unit_size=2.0
		voice.max_distance=20.0
		voice.max_db=0.0
		voice.panning_strength=0.75
		voice.attenuation_filter_cutoff_hz=12000.0
		voice.max_polyphony=1
		director.add_child(voice)
		slots.append({"voice":voice,"key":"","gain":0.0,"exposed":false,"retiring":false})

func _ray(space: PhysicsDirectSpaceState3D,from: Vector3,to: Vector3,player: Node3D) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from,to)
	query.exclude=[player.get_rid()]
	queries_last_tick+=1
	return space.intersect_ray(query)

func _position(slot: Dictionary) -> Vector3:
	var body = slot.body.get_ref()
	if not is_instance_valid(body): return slot.voice.global_position
	var at: Vector3=body.to_global(slot.local)
	if slot.kind=="ocean": at.y=_ocean.surface_height(at)+0.025
	elif slot.kind=="pool": at.y=_pools.level+0.025
	return at

func _exposed(space: PhysicsDirectSpaceState3D,at: Vector3,normal: Vector3,state: Dictionary,player: Node3D) -> bool:
	var upstream: Vector3=-Vector3(state.rain_velocity).normalized()
	return _ray(space,at+normal*0.06,at+normal*0.06+upstream*120.0,player).is_empty()

func _candidates(player: Node3D) -> void:
	_queue.clear()
	var eye: Vector3=player.global_position
	# Small metal roofs need their collider centre, not a lucky hit from a coarse grid.
	for body in _metals:
		if not is_instance_valid(body): continue
		var shape := body.get_child(0) as CollisionShape3D if body.get_child_count()>0 else null
		if shape==null: continue
		var at := shape.global_position
		if Vector2(at.x-eye.x,at.z-eye.z).length()<RANGE:
			_queue.append({"key":"body:%d"%body.get_instance_id(),"at":at,"attached":true})
	var anchor := Vector2i(floori(eye.x/CELL),floori(eye.z/CELL))
	var ground: Array[Dictionary]=[]
	for x in range(-3,4):
		for z in range(-3,4):
			var cell := anchor+Vector2i(x,z)
			var at := Vector3((cell.x+0.5)*CELL,eye.y,(cell.y+0.5)*CELL)
			if at.distance_to(eye)<RANGE:
				ground.append({"key":"cell:%d:%d"%[cell.x,cell.y],"at":at,"attached":false})
	ground.sort_custom(func(a: Dictionary,b: Dictionary): return a.at.distance_squared_to(eye)<b.at.distance_squared_to(eye))
	_queue.append_array(ground)
	# Bound retry history as the player travels; unsuccessful sites retry in 2 s.
	# Retry age is real elapsed time, so resetting the weather clock cannot lock
	# previously sampled sites out. This timer does not produce weather state.
	for key in _attempted.keys():
		if Time.get_ticks_msec()-int(_attempted[key])>2000: _attempted.erase(key)

func physics_update(delta: float,state: Dictionary,player: Node3D) -> void:
	var start := Time.get_ticks_usec()
	queries_last_tick=0
	if state.is_empty(): return
	if _pools==null:
		var weather := _director.get_parent().get_node_or_null("WeatherDirector")
		if weather!=null: _pools=weather.get_node_or_null("RainAccumulation")
	_query_age+=delta
	_scan_age+=delta
	# Moving colliders carry their own patch. Never slide toward a new target.
	for slot in slots:
		if slot.key=="": continue
		if not is_instance_valid(slot.body.get_ref()): slot.retiring=true
		else:
			slot.voice.global_position=_position(slot)
			if slot.voice.global_position.distance_to(player.global_position)>RANGE+3.0: slot.retiring=true
	if _query_age<0.08: return
	_query_age=0.0
	var space := player.get_world_3d().direct_space_state
	if _scan_age>=0.5:
		_scan_age=0.0
		_candidates(player)
	# One live exposure refresh plus one discovery, at most four rays in a tick.
	var live: Dictionary=slots[_cursor%CAP]
	_cursor+=1
	if live.key!="" and not live.retiring:
		var body: Node3D=live.body.get_ref()
		var normal: Vector3=(body.global_basis.inverse().transposed()*Vector3(live.normal)).normalized()
		live.exposed=_exposed(space,_position(live),normal,state,player)
	var free_slot: Dictionary={}
	var counts: Dictionary={}
	for slot in slots:
		if slot.key=="" and free_slot.is_empty(): free_slot=slot
		if slot.key!="": counts[slot.surface]=int(counts.get(slot.surface,0))+1
	while not _queue.is_empty() and not free_slot.is_empty():
		var candidate: Dictionary=_queue.pop_front()
		if _attempted.has(candidate.key): continue
		var used := false
		for slot in slots:
			if slot.key==candidate.key: used=true;break
		if used: continue
		_attempted[candidate.key]=Time.get_ticks_msec()
		var at: Vector3=candidate.at
		var hit := _ray(space,at+Vector3.UP*8.0,at-Vector3.UP*12.0,player)
		var kind := "solid"
		if _ocean!=null and _ocean.has_method("contains_water") and _ocean.contains_water(at):
			var y: float=_ocean.surface_height(at)
			if hit.is_empty() or y>float(hit.position.y):
				hit={"position":Vector3(at.x,y,at.z),"normal":Vector3.UP,"collider":_ocean}
				kind="ocean"
		if hit.is_empty(): break
		var material := "water" if kind=="ocean" else String(hit.collider.get_meta("footstep_surface",""))
		if _pools!=null and _pools.contains_surface(hit.position):
			hit={"position":Vector3(at.x,_pools.level,at.z),"normal":Vector3.UP,"collider":_pools}
			material="water";kind="pool"
		# Never turn sand/gravel into concrete. Missing recorded material stays a gap.
		if not SOURCES.has(material) or hit.normal.y<0.45: break
		if material in ["metal","wood"] and not candidate.attached: break
		if int(counts.get(material,0))>=int(MATERIAL_CAP[material]): break
		if material=="asphalt":
			var top := _ray(space,hit.position+Vector3.UP*0.12,hit.position-Vector3.UP*0.02,player)
			if not top.is_empty() and top.collider.get_meta("footstep_surface","")!="asphalt": break
		if not _exposed(space,hit.position,hit.normal,state,player): break
		var position: Vector3=hit.position+hit.normal*0.025
		free_slot.merge({"key":candidate.key,"body":weakref(hit.collider),"local":hit.collider.to_local(position),"normal":hit.collider.global_basis.transposed()*hit.normal,"surface":material,"kind":kind,"exposed":true,"retiring":false},true)
		var voice: AudioStreamPlayer3D=free_slot.voice
		voice.global_position=position
		voice.stream=_director._stream(SOURCES[material],true)
		if voice.stream is AudioStreamWAV:
			voice.stream.loop_end=roundi(voice.stream.get_length()*voice.stream.mix_rate)
		voice.play(fposmod(float(candidate.key.hash())*0.013,voice.stream.get_length()))
		break
	queries_total+=queries_last_tick
	max_queries=maxi(max_queries,queries_last_tick)
	physics_usec=Time.get_ticks_usec()-start

func update(delta: float,state: Dictionary,player: Node3D,score: float) -> void:
	if state.is_empty(): return
	for slot in slots:
		if slot.key=="": continue
		var target := 0.0
		if slot.exposed and not slot.retiring and player.camera_water_depth<=0.0:
			# Point exposure, not listener exposure: an exposed car remains audible
			# from shelter. Environment retains ritual and underwater arbitration.
			var db: float=float(GAINS[slot.surface])-score*3.0
			target=db_to_linear(db)*pow(float(state.rain_intensity),0.8)
		slot.gain=lerpf(float(slot.gain),target,1.0-exp(-delta*3.0))
		slot.voice.volume_linear=slot.gain
		if slot.retiring and slot.gain<0.0001:
			slot.voice.stop()
			slot.voice.stream=null
			slot.key=""
			slot.gain=0.0

func telemetry() -> Dictionary:
	var active := 0
	var rows: Array=[]
	for slot in slots:
		if slot.key=="": continue
		active+=1
		var at: Vector3=slot.voice.global_position
		rows.append({"key":slot.key,"surface":slot.surface,"position":[at.x,at.y,at.z],"exposed":slot.exposed,"gain":slot.gain,"retiring":slot.retiring})
	return {"active":active,"cap":CAP,"queries_last_tick":queries_last_tick,"queries_total":queries_total,"max_queries":max_queries,"physics_usec":physics_usec,"patches":rows}
