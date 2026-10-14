class_name ShoreAbyss
extends Node3D

signal player_fell(body: Node3D)
const ROAD_END_Z := 142.0
const CENTER := Vector3(0, 0, 196)
const RADIUS := 54.0
const DEPTH := 310.0
const ROUTE_DEPTH := 112.0
const ROUTE_TURNS := 1.35
const SEGMENTS := 160
var _road_curve: Callable
var _material: ShaderMaterial
var _edge_vertices: Array[Vector3] = []
var _route: Node3D

func build(road_curve: Callable) -> void:
	name = "Abyss"
	_road_curve = road_curve
	for offset in [-62.0,-50.0,-41.0,-34.0,-28.0,-23.0,-18.5,-14.5,-11.0,-8.2,-6.0,-4.25,0.0,4.25,5.1,6.4,8.0,10.0,12.4,15.2,18.8,23.5,29.0,36.0,44.0,54.0,66.0,82.0,120.0,240.0,600.0,1800.0,3600.0]:
		var z := ShoreGeometry.fracture_z(float(_road_curve.call(142.0))+offset)
		for _iteration in 6:
			z = ShoreGeometry.fracture_z(float(_road_curve.call(z))+offset)
		_edge_vertices.append(Vector3(float(_road_curve.call(z))+offset,ShoreGeometry.coast_height(offset,z),z))
	_material = ShaderMaterial.new()
	_material.shader = load("res://shaders/environment/abyss_ground.gdshader")
	_material.set_shader_parameter("rock_color",load("res://assets/textures/environment/chasm/rock_face_03_diff_1k.jpg"))
	_material.set_shader_parameter("rock_normal",load("res://assets/textures/environment/chasm/rock_face_03_nor_gl_1k.jpg"))
	_build_throat()
	_build_headland()
	_route = preload("res://src/world/descent_route.gd").new()
	add_child(_route)
	_route.build(self)
	var installation := preload("res://src/world/industrial_chasm.gd").new()
	add_child(installation)
	installation.build(self)
	var collector := preload("res://src/world/collector_gallery.gd").new()
	add_child(collector)
	collector.build()
	_trim_road_overlap()
	_build_fall_trigger()

func update_chasm_influence(influence: float) -> void:
	_material.set_shader_parameter("influence", influence)

func update_weather(_wind_strength: float, _wind_direction: Vector2) -> void:
	pass

func update_daylight(daylight: float) -> void:
	_material.set_shader_parameter("daylight", daylight)

func _edge_point(x: float) -> Vector3:
	for i in _edge_vertices.size()-1:
		var a := _edge_vertices[i]
		var b := _edge_vertices[i+1]
		if x >= a.x and x <= b.x:
			return a.lerp(b,inverse_lerp(a.x,b.x,x))
	return Vector3(x,ShoreGeometry.coast_height(x-float(_road_curve.call(142.0)),142.0),ShoreGeometry.fracture_z(x))

func rim_radius(angle: float) -> float:
	# Keep the entrance tangent to the road. Large bedding fractures, no spikes.
	return RADIUS + (sin(angle*5.0+0.8)*2.1+sin(angle*11.0)*0.8)*pow(sin(angle*0.5),2)

func wall_point(angle: float, depth: float) -> Vector3:
	var radius := rim_radius(angle)
	# The mouth keeps its exact terrain joins; the chamber opens out below it.
	radius += smoothstep(0.0,90.0,depth)*38.0
	radius += (sin(depth*0.11+angle*3.0)*1.2+sin(depth*0.039)*2.0)*smoothstep(0.0,9.0,depth)
	radius += smoothstep(120.0,DEPTH,depth)*12.0
	return CENTER + Vector3(sin(angle)*radius,-depth,-cos(angle)*radius)

func route_point(t: float) -> Vector3:
	if t<0.025:
		var u := t/0.025
		var start := Vector3(float(_road_curve.call(142.0)),0.025,142.0)
		var finish := route_point(0.025)
		var c0 := start+Vector3(0,0,3.2)
		var c1 := finish-Vector3(4.2,-0.8,1.0)
		return start*pow(1.0-u,3)+c0*3.0*pow(1.0-u,2)*u+c1*3.0*(1.0-u)*u*u+finish*u*u*u
	var angle := t * TAU * ROUTE_TURNS
	# Sixteen stair flights, each followed by a level resting landing.
	var flight := minf(t*16.0,16.0)
	var depth: float = (floorf(flight)+minf((flight-floorf(flight))/0.875,1.0))*ROUTE_DEPTH/16.0
	var p := wall_point(angle,depth)
	p += Vector3(-sin(angle),0,cos(angle))*3.7
	p.y = -depth + 0.025
	return p

func excavated_point(angle: float,depth: float) -> Vector3:
	var p := wall_point(angle,depth)
	# Large intersecting joint sets, recessed beyond the protected gallery route.
	var joint := absf(sin(angle*11.0+depth*0.019))*3.8
	joint += absf(sin(angle*7.0-depth*0.047))*2.5
	joint *= smoothstep(0.0,14.0,depth)
	# One bounded recessed cavity between existing collars, stair bearing bands
	# and ritual breakoff panels. Keep wall_point/route_point exactly unchanged.
	# The regular throat grid remains the collision and water boundary authority.
	var cavity := preload("res://src/world/collector_gallery.gd").recess(angle,depth)
	return p+Vector3(sin(angle),0,-cos(angle))*(joint+cavity)

func _build_throat() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var facing := SurfaceTool.new(); facing.begin(Mesh.PRIMITIVE_TRIANGLES)
	var breakoff_script = preload("res://src/world/ritual_breakoff.gd")
	for row in 62:
		var d0 := float(row)*5.0
		var d1 := float(row+1)*5.0
		for i in SEGMENTS:
			var a0 := TAU*float(i)/SEGMENTS
			var a1 := TAU*float(i+1)/SEGMENTS
			_quad(st,excavated_point(a0,d0),excavated_point(a1,d0),excavated_point(a0,d1),excavated_point(a1,d1),false)
			var recess := Vector3(sin((a0+a1)*0.5),0,-cos((a0+a1)*0.5))*4.0 if breakoff_script.section_for(row,i)>=0 else Vector3.ZERO
			_quad(facing,excavated_point(a0,d0)+recess,excavated_point(a1,d0)+recess,excavated_point(a0,d1)+recess,excavated_point(a1,d1)+recess)
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ExcavatedThroat",st.commit(),_material,true).visible=false
	facing.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ExcavatedFacing",facing.commit(),_material,false)
	var breakoff := breakoff_script.new()
	add_child(breakoff); breakoff.build(self,_material)
	# A closed floor below the explorable galleries; falls recover before impact.
	var bottom := CylinderMesh.new()
	bottom.top_radius = 120
	bottom.bottom_radius = 120
	bottom.height = 10
	bottom.radial_segments = 64
	var floor_mesh := ShoreGeometry.add_static_mesh(self,"UnlitSump",bottom,_material,true)
	floor_mesh.position = CENTER + Vector3(0,-DEPTH-5,0)

func _outer_point(angle: float) -> Vector3:
	var direction := Vector3(sin(angle),0,-cos(angle))
	var low := rim_radius(angle)
	var high := 8000.0
	# Intersect the existing irregular terrain edge, not an unrelated cover plane.
	for iteration in 22:
		var distance_along := (low+high)*0.5
		var p := CENTER + direction*distance_along
		var inside := p.x > _edge_vertices[0].x and p.x < _edge_vertices[-1].x and p.z < 850.0 and p.z >= _edge_point(p.x).z
		if inside: low = distance_along
		else: high = distance_along
	var p := CENTER + direction*low
	p.y = ShoreGeometry.coast_height(p.x-float(_road_curve.call(p.z)),p.z)
	if p.z < _edge_point(p.x).z+0.1:
		p = _edge_point(p.x)
	return p

func _build_headland() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var angles: Array[float] = []
	for i in SEGMENTS:
		angles.append(TAU*float(i)/SEGMENTS)
	# Exact terrain column intersections close every near seam.
	for edge in _edge_vertices:
		angles.append(fposmod(atan2(edge.x-CENTER.x,CENTER.z-edge.z),TAU))
	angles.sort()
	for i in angles.size():
		var a0 := angles[i]
		var a1 := angles[(i+1)%angles.size()]
		var rim0 := wall_point(a0,0)
		var rim1 := wall_point(a1,0)
		var outer0 := _outer_point(a0)
		var outer1 := _outer_point(a1)
		for row in 20:
			var t0 := pow(float(row)/20.0,2.0)
			var t1 := pow(float(row+1)/20.0,2.0)
			_quad(st,_headland_point(rim0,outer0,t0),_headland_point(rim1,outer1,t0),_headland_point(rim0,outer0,t1),_headland_point(rim1,outer1,t1))
		# Actual coast thickness closes the visible outer silhouette down to the sump.
		for row in 16:
			var d0 := float(row)/16.0*DEPTH
			var d1 := float(row+1)/16.0*DEPTH
			_quad(st,_skirt(outer0,d0),_skirt(outer1,d0),_skirt(outer0,d1),_skirt(outer1,d1))
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"FracturedHeadlandVolume",st.commit(),_material,true)

func _trim_road_overlap() -> void:
	# The gallery owns the floor inside its curved entrance support strips. The last
	# rotated road box otherwise leaves a second, protruding end wall there.
	var body: StaticBody3D=get_parent().get_node("Terrain/RoadCollisionBed")
	var source: CollisionShape3D=body.get_child(body.get_child_count()-1)
	var half: Vector3=(source.shape as BoxShape3D).size*0.5
	var outline := PackedVector3Array()
	for corner in [Vector3(-half.x,0,-half.z),Vector3(half.x,0,-half.z),Vector3(half.x,0,half.z),Vector3(-half.x,0,half.z)]:
		var at: Vector3=source.transform*corner
		outline.append(Vector3(at.x,0,at.z))
	var remaining: Array[PackedVector3Array]=[outline]
	var points: PackedVector3Array=_route.route_points
	for i in 17:
		var a := points[i]; var b := points[i+1]
		var before := points[maxi(0,i-1)]; var after := points[i+2]
		var side_a := Vector3(-(b-before).z,0,(b-before).x).normalized()*2.2
		var side_b := Vector3(-(after-a).z,0,(after-a).x).normalized()*2.2
		for triangle in [[a-side_a,a+side_a,b-side_b],[a+side_a,b+side_b,b-side_b]]:
			var next: Array[PackedVector3Array]=[]
			for polygon in remaining: next.append_array(_outside_entrance_triangle(polygon,triangle))
			remaining=next
	if remaining.is_empty():
		push_error("Entrance clipping removed the entire road end"); return
	for convex in remaining:
		var vertices := PackedVector3Array()
		for at in convex:
			vertices.append(Vector3(at.x,source.position.y-half.y,at.z))
			vertices.append(Vector3(at.x,source.position.y+half.y,at.z))
		var shape := ConvexPolygonShape3D.new(); shape.points=vertices
		var collider := CollisionShape3D.new(); collider.shape=shape
		body.add_child(collider)
	body.remove_child(source); source.free()

func _outside_entrance_triangle(polygon: PackedVector3Array, triangle: Array) -> Array[PackedVector3Array]:
	# Convex half-plane subtraction avoids sliver/self-touching polygon unions.
	var result: Array[PackedVector3Array]=[]
	var inside := polygon
	var center: Vector3=(triangle[0]+triangle[1]+triangle[2])/3.0
	var planes: Array[Plane]=[]
	for i in 3:
		var a: Vector3=triangle[i]; var b: Vector3=triangle[(i+1)%3]
		var normal := Vector3(-(b-a).z,0,(b-a).x).normalized()
		if normal.dot(center-a)>0: normal=-normal
		planes.append(Plane(normal,normal.dot(a)))
	for i in 3:
		if inside.size()<3: break
		var outside := Geometry3D.clip_polygon(inside,-planes[i])
		var area := 0.0
		for j in outside.size(): area+=outside[j].cross(outside[(j+1)%outside.size()]).y
		if absf(area)>0.0000001: result.append(outside)
		inside=Geometry3D.clip_polygon(inside,planes[i])
	return result

func _headland_point(rim: Vector3, outer: Vector3, t: float) -> Vector3:
	var p := rim.lerp(outer,t)
	var height := ShoreGeometry.coast_height(p.x-float(_road_curve.call(p.z)),p.z)
	p.y = lerpf(0.025,height,smoothstep(0.0,18.0,p.distance_to(rim)))
	if t > 0.999: p.y = outer.y
	return p

func _entrance_clearance(p: Vector3) -> Vector3:
	# Bed the shared mouth lip just below the existing visible entrance treads.
	# Headland, throat collision and visible facing use the same vertex rule.
	if p.y<=-0.5 or p.z<ROAD_END_Z-0.0001 or p.z>ROAD_END_Z+4.0 or absf(p.x-float(_road_curve.call(ROAD_END_Z)))>6.0:
		return p
	var points := PackedVector3Array([Vector3(float(_road_curve.call(140.0)),0.025,140.0)])
	for i in 18: points.append(route_point(float(i)/640.0))
	for i in points.size()-1:
		var a := points[i]; var b := points[i+1]
		var before := points[maxi(0,i-1)]; var after := points[mini(points.size()-1,i+2)]
		var side_a := Vector3(-(b-before).z,0,(b-before).x).normalized()*2.2
		var side_b := Vector3(-(after-a).z,0,(after-a).x).normalized()*2.2
		var tread_b := Vector3(b.x,a.y,b.z)
		for triangle in [[a-side_a,a+side_a,tread_b-side_b],[a+side_a,tread_b+side_b,tread_b-side_b]]:
			var hit: Variant=Geometry3D.segment_intersects_triangle(Vector3(p.x,2.0,p.z),Vector3(p.x,-5.0,p.z),triangle[0],triangle[1],triangle[2])
			if hit!=null: p.y=minf(p.y,hit.y-0.005)
	return p

func _skirt(outer: Vector3,depth: float) -> Vector3:
	var direction := Vector3(outer.x-CENTER.x,0,outer.z-CENTER.z).normalized()
	var p := outer+direction*smoothstep(0.0,90.0,depth)*70.0
	p.y=lerpf(outer.y,-DEPTH,depth/DEPTH)
	return p

func _quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3,localize := true) -> void:
	for triangle in [PackedVector3Array([a,b,c]),PackedVector3Array([b,d,c])]:
		# The water adapter requires the hidden throat's original regular grid.
		if not localize:
			ShoreGeometry.add_triangle(st,_entrance_clearance(triangle[0]),_entrance_clearance(triangle[1]),_entrance_clearance(triangle[2])); continue
		if _entrance_clearance(triangle[0])==triangle[0] and _entrance_clearance(triangle[1])==triangle[1] and _entrance_clearance(triangle[2])==triangle[2]:
			ShoreGeometry.add_triangle(st,triangle[0],triangle[1],triangle[2]); continue
		# Keep original face planes below the 0.5 m mouth band. Moving a rim
		# vertex across a whole five-metre face would also move existing bearings.
		for polygon in [Geometry3D.clip_polygon(triangle,Plane(Vector3.UP,-0.5)),Geometry3D.clip_polygon(triangle,Plane(Vector3.DOWN,0.5))]:
			for i in range(1,polygon.size()-1):
				ShoreGeometry.add_triangle(st,_entrance_clearance(polygon[0]),_entrance_clearance(polygon[i]),_entrance_clearance(polygon[i+1]))

func _build_fall_trigger() -> void:
	var trigger := Area3D.new()
	trigger.name = "AbyssFallTrigger"
	var collision := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(7200,18,1800)
	collision.shape = box
	trigger.position = Vector3(0,-285,700)
	trigger.add_child(collision)
	add_child(trigger)
	trigger.body_entered.connect(func(body: Node3D):
		if body.name == "Player": player_fell.emit(body)
	)
