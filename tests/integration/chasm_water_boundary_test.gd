extends SceneTree
const Boundary := preload("res://src/world/chasm_water_boundary.gd")
const OUT := "res://artifacts/qa/visual/r2-boundary-20261011/"
var failed := false
var faces: PackedVector3Array
var boundary: RefCounted
var checks := 0

func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok:
		if not failed: push_error("R2_BOUNDARY_FAIL "+message)
		failed=true

func reference_radius(angle: float, height: float) -> float:
	# Independent triangle/plane slicing, then double-scalar ray/segment math.
	# Geometry3D's float ray test is ambiguous on shared triangle edges.
	var ray := Vector2(sin(angle),-cos(angle))
	var row := clampi(int(floor(-height/5.0)),0,61)
	var col := int(fposmod(angle,TAU)*ShoreAbyss.SEGMENTS/TAU)%ShoreAbyss.SEGMENTS
	for offset in [-1,0,1]:
		var k := (row*ShoreAbyss.SEGMENTS+posmod(col+offset,ShoreAbyss.SEGMENTS))*6
		for triangle in 2:
			var j := k+triangle*3
			var points: Array[Vector2]=[]
			for edge in 3:
				var a := faces[j+edge]; var b := faces[j+(edge+1)%3]
				if a.y==b.y: continue
				var t := (height-a.y)/(b.y-a.y)
				if t<0 or t>1: continue
				points.append(Vector2(lerpf(a.x,b.x,t),lerpf(a.z,b.z,t)-196.0))
			if points.size()!=2: continue
			var p := points[0]; var q := points[1]; var delta := q-p
			var denominator := cross64(ray,delta)
			if absf(denominator)<0.000001: continue
			var u := cross64(p,ray)/denominator
			if u>=-0.0001 and u<=1.0001: return cross64(p,q)/denominator
	check(false,"reference ray missed wall")
	return NAN

func cross64(a: Vector2,b: Vector2) -> float:
	return a.x*b.y-a.y*b.x

func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var abyss := game.get_node("ShoreWorld/Abyss") as ShoreAbyss
	var basin := abyss.get_node("DescentRoute/RedTidalBasin")
	var water := basin.get_node("RedWater") as MeshInstance3D
	faces=abyss.get_node("ExcavatedThroat").mesh.get_faces()
	boundary=Boundary.new(abyss.get_node("ExcavatedThroat").mesh,ShoreAbyss.SEGMENTS)
	var arrays := water.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	var uv: PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var edges := {}
	for k in range(0,indices.size(),3):
		var a := indices[k]; var b := indices[k+1]; var c := indices[k+2]
		check((vertices[b]-vertices[a]).cross(vertices[c]-vertices[a]).y < -0.00001,"degenerate or reversed triangle")
		for edge in [Vector2i(a,b),Vector2i(b,c),Vector2i(c,a)]:
			var key := Vector2i(mini(edge.x,edge.y),maxi(edge.x,edge.y))
			edges[key]=edges.get(key,0)+1
	var open_edges := 0
	for key in edges:
		check(edges[key] in [1,2],"non-manifold edge")
		if edges[key]==1:
			open_edges+=1
			check(uv[key.x].x==1 and uv[key.y].x==1,"interior mesh crack")
	check(open_edges==Boundary.OUTER_SAMPLES,"perimeter is not one complete ring")
	var results := []
	var maximum_radius := 0.0
	for rise in [0.0,6.0,12.0,18.0,24.0]:
		ShoreRedSeaState.rise=rise; ShoreRedSeaState.agitation=rise/24.0
		var raw_error := 0.0; var minimum_seal := INF; var maximum_seal := -INF
		var residual := 0.0; var min_triangle := INF
		for col in Boundary.OUTER_SAMPLES:
			var angle := TAU*col/Boundary.OUTER_SAMPLES
			raw_error=maxf(raw_error,absf(boundary.radius_at(angle,ShoreRedSeaState.LEVEL+rise)-reference_radius(angle,ShoreRedSeaState.LEVEL+rise)))
		for clock in [0.0,6.3,19.0]:
			ShoreRedSeaState.disturbance_clock=0.0
			var contour := PackedVector3Array()
			for col in Boundary.OUTER_SAMPLES:
				var angle := TAU*col/Boundary.OUTER_SAMPLES
				var radius: float=boundary.wave_radius(angle,clock)
				maximum_radius=maxf(maximum_radius,radius)
				var p := ShoreAbyss.CENTER+Vector3(sin(angle),0,-cos(angle))*radius
				p.y=ShoreRedSeaState.height(p,clock)
				contour.append(p)
				residual=maxf(residual,absf(radius-reference_radius(angle,p.y)-Boundary.SEAL))
				check(ShoreRedSeaState.contains(p),"rendered water outside coarse swim classification")
			for col in contour.size():
				var a := contour[col]; var b := contour[(col+1)%contour.size()]
				check(Vector2(a.x,a.z-196).cross(Vector2(b.x,b.z-196))>0,"self-crossing or collapsed angular edge")
				for fraction in [0.0,0.25,0.5,0.75]:
					# GPU triangles interpolate displaced endpoints along each edge.
					var p := a.lerp(b,fraction)
					var angle := atan2(p.x,196-p.z)
					var seal := Vector2(p.x,p.z-196).length()-reference_radius(angle,p.y)
					minimum_seal=minf(minimum_seal,seal); maximum_seal=maxf(maximum_seal,seal)
			# Projected triangle winding remains valid after the annulus is deformed.
			var deformed := vertices.duplicate()
			for i in vertices.size():
				if uv[i].x==0: continue
				var angle := atan2(vertices[i].x,-vertices[i].z)
				var radius: float=lerpf(Boundary.INNER_RADIUS,boundary.wave_radius(angle,clock),uv[i].x)
				deformed[i]=Vector3(sin(angle),0,-cos(angle))*radius
			for k in range(0,indices.size(),3):
				var area := -(deformed[indices[k+1]]-deformed[indices[k]]).cross(deformed[indices[k+2]]-deformed[indices[k]]).y
				min_triangle=minf(min_triangle,area)
		check(raw_error<0.001,"mean waterline differs from actual triangles")
		check(residual<0.002,"wave/wall fixed-point solve did not converge")
		check(minimum_seal>=0.0 and maximum_seal<0.16,"boundary has a dry gap or excessive overlap")
		check(min_triangle>0.00001,"deformed mesh inverted/degenerate")
		results.append({"rise":rise,"mean_slice_error_m":raw_error,"wave_solve_error_m":residual,"min_seal_m":minimum_seal,"max_seal_m":maximum_seal,"min_double_triangle_area":min_triangle})
		print("R2_SLICE ",results[-1])
	# Explicit row crossings, where a contour based on diagonal endpoints collapses.
	for height in [-115.0,-110.0,-105.0,-100.0,-95.0,-90.0]:
		for col in Boundary.OUTER_SAMPLES:
			var angle := TAU*(col+0.37)/Boundary.OUTER_SAMPLES
			check(absf(boundary.radius_at(angle,height)-reference_radius(angle,height))<0.001,"row-crossing mismatch")
	check(water.position.y==ShoreRedSeaState.LEVEL,"rise applied in model transform")
	check(water.custom_aabb.end.y>24.0+3.0 and maximum_radius<108.0,"culling/region bounds insufficient")
	basin._physics_process(0)
	check(water.material_override.get_shader_parameter("rise")==24.0,"rise uniform not synchronized")
	game.get_node("ShoreRitual").reset_effects()
	basin._physics_process(0)
	check(ShoreRedSeaState.rise==0 and water.material_override.get_shader_parameter("rise")==0,"reset did not restore water")
	var report := {"passed":not failed,"checks":checks,"vertices":vertices.size(),"triangles":indices.size()/3,"open_edges":open_edges,"maximum_radius_m":maximum_radius,"samples":results,"engine":Engine.get_version_info(),"physics":game.get_world_3d().direct_space_state.get_class()}
	var path := OS.get_environment("SHORE_R2_RESULT")
	if path.is_empty(): path=OUT+"boundary-%d.json"%Time.get_ticks_usec()
	var file := FileAccess.open(path,FileAccess.WRITE); file.store_string(JSON.stringify(report,"  ")); file.close()
	print("R2_BOUNDARY_","FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)
