class_name ShoreBasinFloor
extends RefCounted
## A continuous chamber floor with shallow channels and a raised stone approach.
static func height(at: Vector2, entrance: Vector2, relic: Vector2) -> float:
	var nearest := Geometry2D.get_closest_point_to_segment(at,entrance,relic)
	var causeway := 1.0-smoothstep(2.5,5.5,at.distance_to(nearest))
	var delta := at-relic
	var angle := atan2(delta.y,delta.x)
	var joint := pow(1.0-absf(sin(angle*1.5)),12.0)*smoothstep(5.0,12.0,delta.length())
	var bed := -1.75+sin(at.x*0.09+at.y*0.06)*0.22-joint*1.0
	return ShoreRedSeaState.LEVEL+lerpf(bed,0.65,causeway)

static func build(parent: Node3D,material: Material,entrance: Vector3,relic: Vector3) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var entry := Vector2(entrance.x,entrance.z)
	var socket := Vector2(relic.x,relic.z)
	for z in 108:
		for x in 108:
			var a := Vector2(-108+x*2.0,88+z*2.0)
			var b := a+Vector2(2,0); var c := a+Vector2(0,2); var d := a+Vector2(2,2)
			var aa := Vector3(a.x,height(a,entry,socket),a.y)
			var bb := Vector3(b.x,height(b,entry,socket),b.y)
			var cc := Vector3(c.x,height(c,entry,socket),c.y)
			var dd := Vector3(d.x,height(d,entry,socket),d.y)
			ShoreGeometry.add_triangle(st,aa,cc,bb); ShoreGeometry.add_triangle(st,bb,cc,dd)
	st.generate_normals(); st.index()
	ShoreGeometry.add_static_mesh(parent,"ChamberBedrockFloor",st.commit(),material,true)
