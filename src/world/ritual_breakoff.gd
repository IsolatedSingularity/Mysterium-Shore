extends Node3D
## Authored fracture patches on the excavation. Collision and water owner stay intact.
## Primary rock shells resist contact, peel apart, strike a lower shelf and shed it.
const SECTIONS := [Vector2i(31,40),Vector2i(66,75),Vector2i(106,116)]
const RESISTANCE := [0.24,0.58,0.90]
const OFFSETS := [0.0,0.32,0.74]
var pieces: Array[MeshInstance3D]=[]
var origins: Array[Vector3]=[]
var probes: Array[PackedVector3Array]=[]
var released: Array[float]=[]
var contact_distances := [INF,INF,INF]
var contacts := [-1.0,-1.0,-1.0]
var events: Array[Dictionary]=[]
var _impacted: Array[bool]=[]
var _strained := [false,false,false]
var _mass := [false,false,false]
var _tail := [false,false,false]
var _voices: Array[AudioStreamPlayer3D]=[]
var _dust: Array[CPUParticles3D]=[]
var _chips: Array[CPUParticles3D]=[]
var _shelves: Array[Vector3]=[]
var _age := -1.0

static func section_for(row: int, sector: int) -> int:
	if row>=7: return -1
	for i in SECTIONS.size():
		if sector>=SECTIONS[i].x and sector<SECTIONS[i].y: return i
	return -1

func build(abyss: ShoreAbyss, material: Material) -> void:
	name="RitualBreakoff"
	var fresh := StandardMaterial3D.new()
	fresh.albedo_color=Color(0.33,0.32,0.29); fresh.roughness=0.95
	fresh.emission_enabled=true; fresh.emission=Color(0.045,0.036,0.025)
	fresh.cull_mode=BaseMaterial3D.CULL_DISABLED
	for group in SECTIONS.size():
		var spec: Vector2i=SECTIONS[group]
		var triangles: Array=[]
		for k in 4: triangles.append([])
		var points := PackedVector3Array()
		for row in 7:
			for sector in range(spec.x,spec.y):
				var a := abyss.excavated_point(TAU*sector/ShoreAbyss.SEGMENTS,row*5.0)
				var b := abyss.excavated_point(TAU*(sector+1)/ShoreAbyss.SEGMENTS,row*5.0)
				var c := abyss.excavated_point(TAU*sector/ShoreAbyss.SEGMENTS,(row+1)*5.0)
				var d := abyss.excavated_point(TAU*(sector+1)/ShoreAbyss.SEGMENTS,(row+1)*5.0)
				if row<3: points.append_array(PackedVector3Array([a,b,c,d]))
				# Interlocking diagonal joint outlines, with three unequal primary masses.
				var cut := spec.x+3+row/2
				var owner := 0 if sector<cut else (1 if row<2 or sector>spec.y-3 else 2)
				if row>=4: owner=3
				triangles[owner].append([a,b,c]); triangles[owner].append([b,d,c])
		probes.append(points)
		for part in 4:
			_build_shell(triangles[part],material,fresh,group,part)
		# The lower facing has a thick upper fracture edge. It is the impact shelf,
		# and detaches only after its primary mass hits it, not on a parallel timer.
		_shelves.append(abyss.excavated_point(TAU*float(spec.x+spec.y)*0.5/ShoreAbyss.SEGMENTS,20.0))
		_dust.append(_particles(group,true,fresh))
		_chips.append(_particles(group,false,fresh))
	for i in 18:
		var voice := AudioStreamPlayer3D.new()
		voice.bus="ChasmFoley" # existing cavern reverb -> Environment submersion filter
		voice.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		voice.unit_size=70; voice.max_distance=260; voice.max_db=0
		voice.panning_strength=0.75; voice.attenuation_filter_cutoff_hz=9000
		add_child(voice); _voices.append(voice)

func _build_shell(triangles: Array, material: Material, fresh: Material, group: int, part: int) -> void:
	var center := Vector3.ZERO
	for tri in triangles:
		for p in tri: center+=p
	center/=float(triangles.size()*3)
	var outward := Vector3(center.x,0,center.z-196).normalized()*3.8
	var front := SurfaceTool.new(); front.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sides := SurfaceTool.new(); sides.begin(Mesh.PRIMITIVE_TRIANGLES)
	var edges := {}
	for tri in triangles:
		for p in tri: front.add_vertex(p-center)
		for k in 3:
			var a: Vector3=tri[k]; var b: Vector3=tri[(k+1)%3]
			var key := str(a)+"|"+str(b) if str(a)<str(b) else str(b)+"|"+str(a)
			if edges.has(key): edges.erase(key)
			else: edges[key]=[a,b]
		for k in [2,1,0]: sides.add_vertex(tri[k]+outward-center)
	for edge in edges.values():
		var a: Vector3=edge[0]-center; var b: Vector3=edge[1]-center
		for p in [a,b,a+outward,b,b+outward,a+outward]: sides.add_vertex(p)
	front.generate_normals(); sides.generate_normals()
	var mesh := front.commit(); mesh.surface_set_material(0,material)
	sides.commit(mesh); mesh.surface_set_material(1,fresh)
	var piece := MeshInstance3D.new(); piece.mesh=mesh
	piece.name="Fracture_%d_%d"%[group,part]; piece.position=center
	add_child(piece); pieces.append(piece); origins.append(center)
	released.append(-1.0); _impacted.append(false)

func _particles(group: int, dust: bool, fresh: Material) -> CPUParticles3D:
	var emitter := CPUParticles3D.new()
	emitter.name=("Dust" if dust else "Spalls")+str(group)
	emitter.emitting=false; emitter.one_shot=true; emitter.use_fixed_seed=true; emitter.seed=821+group
	emitter.amount=22 if dust else 44; emitter.lifetime=3.4 if dust else 3.0
	emitter.explosiveness=0.64; emitter.local_coords=false
	emitter.direction=Vector3(0,-1,0); emitter.spread=65
	emitter.initial_velocity_min=1.5; emitter.initial_velocity_max=5.0 if dust else 11.0
	emitter.gravity=Vector3(0,-0.9 if dust else -9.8,0)
	emitter.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	emitter.emission_box_extents=Vector3(5,1,3)
	emitter.scale_amount_min=0.8 if dust else 0.12; emitter.scale_amount_max=2.2 if dust else 0.65
	if dust:
		var quad := QuadMesh.new(); quad.size=Vector2(3,3)
		var mat := ShaderMaterial.new(); mat.shader=preload("res://shaders/effects/fracture_dust.gdshader")
		quad.material=mat; emitter.mesh=quad
		var gradient := Gradient.new()
		gradient.set_color(0,Color(0.45,0.36,0.30,0.3)); gradient.set_color(1,Color(0.45,0.36,0.30,0))
		emitter.color_ramp=gradient
	else:
		var chip := PrismMesh.new(); chip.size=Vector3(1,1.4,0.8); chip.material=fresh
		emitter.mesh=chip; emitter.angular_velocity_min=-100; emitter.angular_velocity_max=110
	emitter.visibility_aabb=AABB(Vector3(-80,-180,-80),Vector3(160,220,160))
	add_child(emitter); return emitter

func _event(kind: String, group: int, position: Vector3, clip: String, db: float, pitch: float=1.0) -> void:
	events.append({"age":_age,"kind":kind,"group":group,"position":str(position),"clip":clip,"voice_started":false})
	for voice in _voices:
		if not voice.playing:
			voice.global_position=position; voice.volume_db=db; voice.pitch_scale=pitch
			voice.stream=ShoreResourceCatalog.get_resource("res://assets/audio/destruction/"+clip+".wav")
			voice.play(); events[-1]["voice_started"]=true; break

func _burst(group: int, at: Vector3) -> void:
	for emitter in [_dust[group],_chips[group]]:
		emitter.global_position=at; emitter.visible=true; emitter.restart(true); emitter.emitting=true

func update_contact(age: float, crown: ShoreLighthouse, _delta: float) -> void:
	_age=age
	var inverse := crown._head.global_transform.affine_inverse()
	var scale_m := crown._head.global_basis.x.length()
	var radius := 730.0*crown.lantern_radius_scale
	var lower := crown.deck_height
	var upper := lower+0.08*crown.lantern_axial_scale
	for group in SECTIONS.size():
		if contacts[group]<0:
			var nearest := INF
			for point in probes[group]:
				var local := inverse*point
				var radial := 0.0
				for facet in 32:
					var angle := TAU*(facet+0.5)/32.0
					radial=maxf(radial,local.x*cos(angle)+local.z*sin(angle)-radius*cos(PI/32.0))
				var axial := maxf(lower-local.y,maxf(0.0,local.y-upper))
				nearest=minf(nearest,Vector2(radial,axial).length()*scale_m)
			contact_distances[group]=nearest
			if age>1 and nearest<5 and not _strained[group]:
				_strained[group]=true
				_event("strain",group,origins[group*4],"strain",-13.0+group)
			if age>1 and nearest<1.5:
				contacts[group]=age
				_event("contact",group,origins[group*4],"fracture",-8.0)
		if contacts[group]<0: continue
		var pressure_age: float=age-contacts[group]
		var shelf_index := group*4+3
		var shelf_inward := Vector3(-origins[shelf_index].x,0,196-origins[shelf_index].z).normalized()
		# A thick jointed shelf buckles into the cavity under the crown's load.
		# Its visible upper edge is the actual target of the authored primary paths.
		var buckle := smoothstep(0.0,RESISTANCE[group]+0.9,pressure_age)
		if released[shelf_index]<0:
			pieces[shelf_index].position=origins[shelf_index]+shelf_inward*11.0*buckle
		for part in 3:
			var i := group*4+part
			var delay: float=RESISTANCE[group]+OFFSETS[part]
			var inward := Vector3(-origins[i].x,0,196-origins[i].z).normalized()
			if pressure_age<delay:
				# Separate on existing joints while still supported: readable resistance.
				var strain := smoothstep(0,delay,pressure_age)
				pieces[i].position=origins[i]+inward*strain*(0.22+part*0.26)
				pieces[i].rotation=Vector3(0.018,0,0.025)*strain*(part+1)
				continue
			if released[i]<0:
				released[i]=contacts[group]+delay
				_event("primary_detachment",group,origins[i],"fracture" if part==1 else "impact_"+["a","b","c"][group],-5.0 if part==0 else -10.0,1.0+part*0.035)
				if part==0: _burst(group,origins[i])
			var t: float=age-released[i]
			var hit_time := 1.05+part*0.16
			var shelf := _shelves[group]+shelf_inward*11.0
			var start := origins[i]+inward*(0.22+part*0.26)
			var hit := Vector3(shelf.x,shelf.y+2.4,shelf.z)+inward*0.6
			if t<hit_time:
				var u := t/hit_time
				pieces[i].position=start.lerp(hit,u*u)
			else:
				if not _impacted[i]:
					_impacted[i]=true
					_event("shelf_impact",group,hit,"impact_"+["c","a","b"][part],-4.0 if part==0 else -9.0)
					if part==0:
						released[group*4+3]=age
						_event("secondary_fracture",group,shelf,"secondary",-8)
						_burst(group,shelf)
				var fall := t-hit_time
				pieces[i].position=hit+inward*(fall*(11+part*2))+Vector3.DOWN*(fall*5+4.9*fall*fall)
			pieces[i].rotation=Vector3(0.13+part*0.12,-0.06*(group-1),0.14*(part-1))*t
		var secondary := group*4+3
		if released[secondary]>=0:
			var t: float=age-released[secondary]
			var inward := Vector3(-origins[secondary].x,0,196-origins[secondary].z).normalized()
			pieces[secondary].position=origins[secondary]+inward*(11.0+t*8.0)+Vector3.DOWN*4.9*t*t
			pieces[secondary].rotation=Vector3(-0.14,0.08,0.11)*t
			if not _mass[group] and t>0.22:
				_mass[group]=true; _event("mass_movement",group,pieces[secondary].position,"mass",-12)
			if not _tail[group] and t>0.82:
				_tail[group]=true; _event("settling",group,pieces[secondary].position,"settle",-13.0-group)
				_chips[group].global_position=pieces[secondary].position
				_chips[group].restart(true); _chips[group].emitting=true

func reset() -> void:
	for i in pieces.size():
		released[i]=-1; _impacted[i]=false
		pieces[i].position=origins[i]; pieces[i].rotation=Vector3.ZERO
	for i in 3:
		contacts[i]=-1; contact_distances[i]=INF; _strained[i]=false; _mass[i]=false; _tail[i]=false
	for emitter in _dust+_chips: emitter.emitting=false; emitter.visible=false; emitter.restart(true); emitter.emitting=false
	for voice in _voices: voice.stop()
	events.clear(); _age=-1

func telemetry() -> Dictionary:
	return {"released":released.duplicate(),"contacts":contacts.duplicate(),"distance_to_rendered_lantern":contact_distances.duplicate(),"events":events.duplicate(true),"positions":pieces.map(func(p): return str(p.position))}
