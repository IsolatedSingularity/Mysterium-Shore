class_name ShoreGroundSurface
extends RefCounted

## Exact barycentric sampling of the same triangles used by terrain collision.
## Small XZ buckets keep foliage construction linear in the number of roots.
var cells: Dictionary = {}
var road_curve: Callable
const CELL := 16.0

func add_triangle(a: Vector3,b: Vector3,c: Vector3) -> void:
	var low := Vector2(minf(a.x,minf(b.x,c.x)),minf(a.z,minf(b.z,c.z)))
	var high := Vector2(maxf(a.x,maxf(b.x,c.x)),maxf(a.z,maxf(b.z,c.z)))
	# Far backdrop has no placed objects. Keep only the supported terrain region.
	if low.x>180.0: return
	for x in range(floori(low.x/CELL),floori(minf(high.x,180.0)/CELL)+1):
		for z in range(floori(low.y/CELL),floori(high.y/CELL)+1):
			var key := Vector2i(x,z)
			if not cells.has(key): cells[key]=[]
			cells[key].append([a,b,c])

func height(x: float,z: float) -> float:
	var road := float(road_curve.call(z))
	if absf(x-road)<=4.35: return 0.025
	var p := Vector2(x,z)
	for tri in cells.get(Vector2i(floori(x/CELL),floori(z/CELL)),[]):
		var a: Vector3=tri[0]; var b: Vector3=tri[1]; var c: Vector3=tri[2]
		var ab := Vector2(b.x-a.x,b.z-a.z)
		var ac := Vector2(c.x-a.x,c.z-a.z)
		var ap := p-Vector2(a.x,a.z)
		var determinant := ab.cross(ac)
		if absf(determinant)<0.00001: continue
		var u := ap.cross(ac)/determinant
		var v := ab.cross(ap)/determinant
		if u>=-0.0001 and v>=-0.0001 and u+v<=1.0001:
			return a.y+(b.y-a.y)*u+(c.y-a.y)*v
	push_error("Ground sample outside authored triangles: "+str(p))
	return 0.0
