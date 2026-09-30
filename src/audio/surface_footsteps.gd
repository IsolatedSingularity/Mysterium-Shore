extends RefCounted

const ROOT := "res://assets/audio/footsteps/"
var _streams: Dictionary = {}
var _last: Dictionary = {}
var _rng := RandomNumberGenerator.new()
func _init() -> void:
	_rng.seed=99173
	for surface in ["asphalt","gravel","metal","water","grass","wood"]:
		var variants: Array[AudioStream] = []
		for i in 4:
			variants.append(ShoreResourceCatalog.get_resource(ROOT+surface+"/"+str(i)+".wav") as AudioStream)
		_streams[surface]=variants
		_last[surface]=-1

func choose(player: ShorePlayer) -> String:
	if player.is_in_water: return "water"
	var query := PhysicsRayQueryParameters3D.create(player.global_position,player.global_position+Vector3.DOWN*1.4)
	query.exclude=[player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty(): return "gravel"
	if hit.collider.has_meta("footstep_surface"):
		return String(hit.collider.get_meta("footstep_surface"))
	var path := str(hit.collider.get_path())
	if "GallerySupport" in path or "ObservationPier" in path or "Collars" in path or "SwimAccessRamp" in path: return "metal"
	if "Morrow" in path or "Launch" in path: return "wood"
	if "RoadBed" in path or "RoadCollision" in path or "Asphalt" in path: return "asphalt"
	if "Cliff" in path: return "grass"
	return "gravel"

func next(surface: String) -> AudioStream:
	var previous: int = _last[surface]
	var index := _rng.randi_range(0,2)
	if index>=previous and previous>=0: index+=1
	_last[surface]=index
	return _streams[surface][index]
