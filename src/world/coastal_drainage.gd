extends RefCounted
## One surveyed shingle pocket, not a second terrain height authority.
## Deformation is applied to the original triangles before render/collision build.
const CENTER := Vector2(-12.30245,122.0)
const LEVEL := -1.055
const BOUNDS := Rect2(-16.0,119.8,7.0,4.4)

static func cut(at: Vector3) -> Vector3:
	var p:=Vector2(at.x,at.z)-CENTER
	var radius:=Vector2(p.x/0.95,p.y/1.35).length()
	var bowl:=0.22*pow(maxf(0.0,1.0-radius*radius),2.0)
	# Narrow erosion path joins rainfall-fed uphill gravel to the pocket, then
	# exits downhill. It never crosses the road, guardrail footing or tidal band.
	var center_z:=0.10*sin(p.x*1.8)
	var channel:=0.026*(1.0-smoothstep(0.08,0.30,absf(p.y-center_z)))
	channel*=smoothstep(-3.6,-2.9,p.x)*(1.0-smoothstep(2.4,3.0,p.x))
	at.y-=maxf(bowl,channel)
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
