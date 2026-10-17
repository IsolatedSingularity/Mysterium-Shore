extends RefCounted
## One upper-beach deposition patch. Applied before mesh/ground/collision build.
const BOUNDS := Rect2(-17.0,18.0,12.0,23.0)
static func weight(at: Vector3) -> float:
	return smoothstep(-17.0,-14.0,at.x)*(1.0-smoothstep(-8.0,-5.0,at.x))*smoothstep(18.0,22.0,at.z)*(1.0-smoothstep(36.0,41.0,at.z))*smoothstep(-3.35,-2.85,at.y)
static func cut(at: Vector3) -> Vector3:
	var w:=weight(at)
	# Low oblique deposition ridges interrupted by shallow downslope rills.
	var ridge:=0.14*sin(at.x*2.0+0.28*at.z+0.65*sin(at.z*0.7))
	var rill:=0.075*exp(-pow((at.z-28.0-0.7*sin(at.x*0.45))/0.46,2.0))
	at.y+=w*(ridge-rill)
	return at
static func intersects(a: Vector3,b: Vector3,c: Vector3) -> bool:
	var low:=Vector2(minf(a.x,minf(b.x,c.x)),minf(a.z,minf(b.z,c.z)))
	var high:=Vector2(maxf(a.x,maxf(b.x,c.x)),maxf(a.z,maxf(b.z,c.z)))
	return BOUNDS.intersects(Rect2(low,high-low),true)
static func subdivide(a: Vector3,b: Vector3,c: Vector3,depth: int,result: Array) -> void:
	if depth==0:
		result.append([cut(a),cut(b),cut(c)])
		return
	var ab:=(a+b)*0.5;var bc:=(b+c)*0.5;var ca:=(c+a)*0.5
	subdivide(a,ab,ca,depth-1,result)
	subdivide(ab,b,bc,depth-1,result)
	subdivide(ca,bc,c,depth-1,result)
	subdivide(ab,bc,ca,depth-1,result)
