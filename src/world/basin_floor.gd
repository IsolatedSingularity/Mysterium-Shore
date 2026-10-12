class_name ShoreBasinFloor
extends RefCounted
## Closed sediment fill. Its perimeter samples the actual excavation triangles.
const BED_DEPTH := 8.0
const RINGS := 64
const SAMPLES := 320
const BOTTOM := -140.0

static func height(at: Vector2, _entrance: Vector2, relic: Vector2) -> float:
	var delta := at-Vector2(ShoreAbyss.CENTER.x,ShoreAbyss.CENTER.z)
	var bed := -BED_DEPTH+sin(at.x*0.085+at.y*0.047)*0.23+sin(at.y*0.14-at.x*0.032)*0.16
	var burial := exp(-at.distance_squared_to(relic)/18.0)*0.48
	return ShoreRedSeaState.LEVEL+bed+burial+smoothstep(68.0,92.0,delta.length())*1.8

static func build(parent: Node3D,material: Material,entrance: Vector3,relic: Vector3) -> void:
	var throat := parent.get_parent().get_parent().get_node("ExcavatedThroat") as MeshInstance3D
	var boundary := preload("res://src/world/chasm_water_boundary.gd").new(throat.mesh,ShoreAbyss.SEGMENTS)
	var entry := Vector2(entrance.x,entrance.z)
	var socket := Vector2(relic.x,relic.z)
	var vertices := PackedVector3Array([Vector3(0,height(Vector2(0,196),entry,socket),196)])
	var indices := PackedInt32Array()
	for ring in RINGS:
		var fraction := float(ring+1)/RINGS
		for col in SAMPLES:
			var angle := TAU*col/SAMPLES
			var direction := Vector2(sin(angle),-cos(angle))
			var radius := boundary.radius_at(angle,ShoreRedSeaState.LEVEL-BED_DEPTH)
			var at := Vector2(0,196)+direction*radius*fraction
			var y := height(at,entry,socket)
			for iteration in 4:
				radius=boundary.radius_at(angle,y)+0.45
				at=Vector2(0,196)+direction*radius*fraction
				y=height(at,entry,socket)+smoothstep(0.84,1.0,fraction)*1.2
			vertices.append(Vector3(at.x,y,at.y))
	for col in SAMPLES:
		indices.append_array(PackedInt32Array([0,1+col,1+(col+1)%SAMPLES]))
	for ring in RINGS-1:
		for col in SAMPLES:
			var a := 1+ring*SAMPLES+col
			var b := 1+ring*SAMPLES+(col+1)%SAMPLES
			indices.append_array(PackedInt32Array([a,a+SAMPLES,b,b,a+SAMPLES,b+SAMPLES]))
	# Closed skirt and bottom extend behind the excavation, never a floating sheet.
	var skirt := vertices.size()
	for col in SAMPLES:
		var angle := TAU*col/SAMPLES
		var radius := maxf(boundary.radius_at(angle,BOTTOM)+0.6,Vector2(vertices[1+(RINGS-1)*SAMPLES+col].x,vertices[1+(RINGS-1)*SAMPLES+col].z-196).length())
		vertices.append(Vector3(sin(angle)*radius,BOTTOM,196-cos(angle)*radius))
	var bottom_center := vertices.size()
	vertices.append(Vector3(0,BOTTOM,196))
	for col in SAMPLES:
		var next := (col+1)%SAMPLES
		var a := 1+(RINGS-1)*SAMPLES+col
		var b := 1+(RINGS-1)*SAMPLES+next
		indices.append_array(PackedInt32Array([a,skirt+col,b,b,skirt+col,skirt+next,bottom_center,skirt+next,skirt+col]))
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in indices:
		var v := vertices[i]
		st.set_uv(Vector2(v.x,v.z)/2.04)
		st.add_vertex(v)
	st.generate_normals(); st.generate_tangents(); st.index()
	ShoreGeometry.add_static_mesh(parent,"ChamberSedimentFill",st.commit(),material,true)
