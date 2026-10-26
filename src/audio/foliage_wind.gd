extends RefCounted
## Located wind uses the actual existing foliage instances, never a new biome map.
const CAP := 4
const SOURCES := {"grass":"res://assets/audio/weather/outdoor/grass-wind.wav",
	"pine":"res://assets/audio/weather/materials/forest.ogg"}
var slots: Array[Dictionary]=[]
var sites: Array[Dictionary]=[]
var _age := 1.0
var _cursor := 0
var _director: Node3D
var queries_last_tick := 0
var max_queries := 0

func build(director: Node3D) -> void:
	_director=director
	var props := director.get_parent().get_node("ShoreWorld/Props")
	for batch in props.find_children("NatureBatch_*","MultiMeshInstance3D",true,false):
		var kind := "grass" if "Grass" in str(batch.name) else "pine"
		var box: AABB=batch.multimesh.mesh.get_aabb()
		for i in batch.multimesh.instance_count:
			var transform: Transform3D=batch.global_transform*batch.multimesh.get_instance_transform(i)
			var at := transform*(box.position+box.size*Vector3(0.5,0.5,0.5))
			sites.append({"key":str(batch.get_path())+":"+str(i),"at":at,"kind":kind})
	for i in CAP:
		var voice := AudioStreamPlayer3D.new()
		voice.name="FoliageWind%d"%i;voice.bus="Wind"
		voice.unit_size=4.0;voice.max_distance=24.0;voice.max_db=0.0
		voice.volume_db=-80.0;voice.panning_strength=0.7
		voice.attenuation_filter_cutoff_hz=12000.0
		director.add_child(voice)
		slots.append({"voice":voice,"key":"","gain":0.0,"exposure":1.0,"retiring":false})

func physics_update(delta: float,state: Dictionary,player: Node3D) -> void:
	queries_last_tick=0
	if state.is_empty():return
	_age+=delta
	if _age<0.25:return
	_age=0.0
	var eye: Vector3=player.global_position
	for slot in slots:
		if slot.key!="" and slot.voice.global_position.distance_to(eye)>24.0:slot.retiring=true
	var near: Array[Dictionary]=[]
	for site in sites:
		if site.at.distance_squared_to(eye)<18.0*18.0:near.append(site)
	near.sort_custom(func(a: Dictionary,b: Dictionary):return a.at.distance_squared_to(eye)<b.at.distance_squared_to(eye))
	for site in near:
		var occupied := false
		var family := 0
		var free_slot: Dictionary={}
		for slot in slots:
			if slot.key==site.key:occupied=true
			if slot.key!="" and slot.get("kind","")==site.kind:family+=1
			if slot.key=="" and free_slot.is_empty():free_slot=slot
		if occupied or family>=2 or free_slot.is_empty():continue
		free_slot.merge({"key":site.key,"kind":site.kind,"retiring":false},true)
		var voice: AudioStreamPlayer3D=free_slot.voice
		voice.global_position=site.at
		voice.stream=_director._stream(SOURCES[site.kind],true)
		if voice.stream is AudioStreamWAV:voice.stream.loop_end=roundi(voice.stream.get_length()*voice.stream.mix_rate)
		voice.play(fposmod(float(site.key.hash())*.023,voice.stream.get_length()))
		break
	# Directional cover at the vegetation, not the listener; one ray per update.
	var slot: Dictionary=slots[_cursor%CAP];_cursor+=1
	if slot.key=="" or slot.retiring:return
	var at: Vector3=slot.voice.global_position
	var wind: Vector2=state.wind_direction
	var query := PhysicsRayQueryParameters3D.create(at,at-Vector3(wind.x,0,wind.y)*12.0)
	query.exclude=[player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	slot.exposure=1.0 if hit.is_empty() else 0.3
	queries_last_tick=1;max_queries=1

func update(delta: float,state: Dictionary,player: Node3D,score: float) -> void:
	if state.is_empty():return
	for slot in slots:
		if slot.key=="":continue
		var target := 0.0
		if not slot.retiring and player.camera_water_depth<=0.0:
			var wind := pow(clampf(float(state.wind_strength),0,1),1.4)
			var db := lerpf(-25.0,6.0 if slot.kind=="grass" else -3.0,wind)-score*2.0
			target=db_to_linear(db)*float(slot.exposure)
		slot.gain=lerpf(float(slot.gain),target,1.0-exp(-delta*2.8))
		slot.voice.volume_linear=slot.gain
		if slot.retiring and slot.gain<0.0001:
			slot.voice.stop();slot.voice.stream=null;slot.key="";slot.gain=0.0

func telemetry() -> Dictionary:
	var rows: Array=[]
	for slot in slots:
		if slot.key!="":rows.append({"key":slot.key,"kind":slot.kind,"position":str(slot.voice.global_position),"gain":slot.gain,"exposure":slot.exposure})
	return {"cap":CAP,"voices":rows,"queries_last_tick":queries_last_tick,"max_queries":max_queries}
