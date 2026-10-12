extends Node3D
## Three authored excavation facing sections. The original collision and water
## boundary remain intact; the visible fracture beds are recessed four metres.
const SECTIONS := [Vector2i(31,37),Vector2i(67,74),Vector2i(108,114)]
var pieces: Array[MeshInstance3D]=[]
var origins: Array[Vector3]=[]
var probes: Array[PackedVector3Array]=[]
var released := [-1.0,-1.0,-1.0]
var contact_distances := [INF,INF,INF]
var _sounds: Array[AudioStreamPlayer3D]=[]
var _grit: Array[AudioStreamPlayer3D]=[]
var _ages := [0.0,0.0,0.0]

static func section_for(row: int, sector: int) -> int:
	if row>=3: return -1
	for i in SECTIONS.size():
		if sector>=SECTIONS[i].x and sector<SECTIONS[i].y: return i
	return -1

func build(abyss: ShoreAbyss, material: Material) -> void:
	name="RitualBreakoff"
	for spec in SECTIONS:
		var front := SurfaceTool.new(); front.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points := PackedVector3Array()
		var middle := abyss.excavated_point(TAU*float(spec.x+spec.y)*0.5/ShoreAbyss.SEGMENTS,7.5)
		for row in 3:
			for sector in range(spec.x,spec.y):
				var a := abyss.excavated_point(TAU*sector/ShoreAbyss.SEGMENTS,row*5.0)
				var b := abyss.excavated_point(TAU*(sector+1)/ShoreAbyss.SEGMENTS,row*5.0)
				var c := abyss.excavated_point(TAU*sector/ShoreAbyss.SEGMENTS,(row+1)*5.0)
				var d := abyss.excavated_point(TAU*(sector+1)/ShoreAbyss.SEGMENTS,(row+1)*5.0)
				points.append(a); points.append(b); points.append(c); points.append(d)
				abyss._quad(front,a-middle,b-middle,c-middle,d-middle)
				var outward := Vector3(middle.x,0,middle.z-196).normalized()*3.8
				if row==0: abyss._quad(front,b-middle,a-middle,b+outward-middle,a+outward-middle)
				if row==2: abyss._quad(front,c-middle,d-middle,c+outward-middle,d+outward-middle)
				if sector==spec.x: abyss._quad(front,a-middle,c-middle,a+outward-middle,c+outward-middle)
				if sector==spec.y-1: abyss._quad(front,d-middle,b-middle,d+outward-middle,b+outward-middle)
				abyss._quad(front,b+outward-middle,a+outward-middle,d+outward-middle,c+outward-middle)
		front.generate_normals()
		var piece := ShoreGeometry.add_static_mesh(self,"RimSection",front.commit(),material,false)
		piece.position=middle; pieces.append(piece); origins.append(middle); probes.append(points)
		var sound := AudioStreamPlayer3D.new()
		sound.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/anchor_pickup.wav")
		sound.bus="Ritual"; sound.volume_db=-5.0; sound.pitch_scale=0.60+pieces.size()*0.07
		sound.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
		sound.panning_strength=0.6; sound.attenuation_filter_cutoff_hz=6000
		piece.add_child(sound); _sounds.append(sound)
		var grit := AudioStreamPlayer3D.new()
		grit.stream=ShoreResourceCatalog.get_resource("res://assets/audio/footsteps/gravel/"+str(pieces.size()-1)+".wav")
		grit.bus="Ritual"; grit.volume_db=-4.0; grit.pitch_scale=0.55
		grit.attenuation_model=AudioStreamPlayer3D.ATTENUATION_DISABLED
		grit.panning_strength=0.6; piece.add_child(grit); _grit.append(grit)

func update_contact(age: float, crown: ShoreLighthouse, delta: float) -> void:
	# The lantern's rendered polygonal cylinder, including its actual rigid pose.
	var inverse := crown._head.global_transform.affine_inverse()
	var scale_m := crown._head.global_basis.x.length()
	var radius := 730.0*crown.lantern_radius_scale
	var lower := crown.deck_height
	var upper := lower+0.08*crown.lantern_axial_scale
	for i in pieces.size():
		if released[i]<0.0:
			var nearest := INF
			for point in probes[i]:
				var local := inverse*point
				# Distance to the rendered 32-sided lantern prism's half spaces.
				# This rejects the small corners of a circumscribing round cylinder.
				var radial := 0.0
				for facet in 32:
					var angle := TAU*(facet+0.5)/32.0
					radial=maxf(radial,local.x*cos(angle)+local.z*sin(angle)-radius*cos(PI/32.0))
				var axial := maxf(lower-local.y,maxf(0.0,local.y-upper))
				nearest=minf(nearest,Vector2(radial,axial).length()*scale_m)
			contact_distances[i]=nearest
			if age>1.0 and nearest<1.5:
				released[i]=age; _sounds[i].play(); _grit[i].play()
		else:
			_ages[i]+=delta
			var t: float=_ages[i]
			var inward := Vector3(-origins[i].x,0,196-origins[i].z).normalized()
			pieces[i].position=origins[i]+inward*minf(t*7.0,21.0)+Vector3.DOWN*minf(4.9*t*t,95.0)
			pieces[i].rotation=Vector3(0.12,-0.06,0.16)*(i+1)*minf(t,3.0)

func reset() -> void:
	for i in pieces.size():
		released[i]=-1.0; _ages[i]=0.0; contact_distances[i]=INF
		pieces[i].position=origins[i]; pieces[i].rotation=Vector3.ZERO; _sounds[i].stop(); _grit[i].stop()

func telemetry() -> Dictionary:
	return {"released":released.duplicate(),"distance_to_rendered_lantern":contact_distances.duplicate(),"positions":pieces.map(func(p): return str(p.position))}
