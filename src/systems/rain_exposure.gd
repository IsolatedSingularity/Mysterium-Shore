extends RefCounted
## Small world-anchored rain occlusion cache. No per-particle physics.
## Collision surfaces own cover; player altitude alone is never a roof test.
const SIDE := 17
const CELL := 3.0
const TOP := 180.0
const BOTTOM := -150.0
var texture: ImageTexture
var origin := Vector2.ZERO
var eye_exposure := 1.0
var wind_exposure := 1.0
var region := "coast"
var roof_contact := Vector3.ZERO
var has_roof := false
var rain_direction := Vector3(-0.2,-1.0,0.0).normalized()
var queries_last_tick := 0
var _image: Image
var _cells: Dictionary = {}
var _pending: Array[Vector2i] = []
var _anchor := Vector2i(999999,999999)
var _eye_age := 1.0
var _exclude: Array[RID] = []

func configure(player: CharacterBody3D) -> void:
	_exclude=[player.get_rid()]
	_image=Image.create(SIDE,SIDE,false,Image.FORMAT_RF)
	_image.fill(Color(TOP,0,0,1)) # Unknown cells fail closed until queried.
	texture=ImageTexture.create_from_image(_image)

func update(delta: float, player: Node3D, direction: Vector2, strength: float, world: Node3D) -> void:
	queries_last_tick=0
	var p: Vector3=player.get_node("FirstPersonCamera").global_position
	var anchor := Vector2i(floori(p.x/CELL),floori(p.z/CELL))
	if anchor!=_anchor:
		_anchor=anchor
		origin=Vector2(anchor-Vector2i(8,8))*CELL
		_pending.clear()
		var keep: Dictionary={}
		for y in SIDE:
			for x in SIDE:
				var key := anchor+Vector2i(x-8,y-8)
				if _cells.has(key): keep[key]=_cells[key]
				else: _pending.append(key)
				_image.set_pixel(x,y,Color(float(keep.get(key,TOP)),0,0,1))
		_cells=keep
		_pending.sort_custom(func(a: Vector2i,b: Vector2i): return a.distance_squared_to(anchor)<b.distance_squared_to(anchor))
	var space := player.get_world_3d().direct_space_state
	# At most 8 cover columns per physics tick, reused while the player stays nearby.
	for i in mini(8,_pending.size()):
		var key: Vector2i=_pending.pop_front()
		var at := Vector3(key.x*CELL,TOP,key.y*CELL)
		var query := PhysicsRayQueryParameters3D.create(at,Vector3(at.x,BOTTOM,at.z))
		query.exclude=_exclude
		var hit := space.intersect_ray(query)
		queries_last_tick+=1
		var height: float=hit.position.y if not hit.is_empty() else BOTTOM
		_cells[key]=height
		var pixel := key-_anchor+Vector2i(8,8)
		_image.set_pixel(pixel.x,pixel.y,Color(height,0,0,1))
	if queries_last_tick>0: texture.update(_image)
	_eye_age+=delta
	if _eye_age>=0.1:
		_eye_age=0.0
		var upstream := -rain_direction
		var cover := PhysicsRayQueryParameters3D.create(p,p+upstream*120.0)
		cover.exclude=_exclude
		var hit := space.intersect_ray(cover)
		has_roof=not hit.is_empty()
		eye_exposure=0.0 if has_roof else 1.0
		if has_roof: roof_contact=hit.position
		queries_last_tick+=1
		var offset: float=p.x-world.road_center(p.z)
		region="gallery" if p.y < -4.0 else ("hill" if p.y>37.0 else ("forest" if offset>10.0 else "coast"))
		wind_exposure={"coast":1.0,"forest":0.55,"hill":1.0,"gallery":0.18}[region]
		wind_exposure*=lerpf(0.3,1.0,eye_exposure)

func roof_height(at: Vector3) -> float:
	return float(_cells.get(Vector2i(roundi(at.x/CELL),roundi(at.z/CELL)),TOP))
