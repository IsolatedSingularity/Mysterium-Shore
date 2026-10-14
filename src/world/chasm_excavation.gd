extends RefCounted
## Authored inland cavities. Original wall_point remains the frozen route datum.
## Both visible facing and collision/water throat sample this same displacement.
static func offset(angle: float, depth: float) -> float:
	var a := fposmod(angle,TAU)
	# South-facing sectors abut the severed coast; keep the lobe inland.
	var east := smoothstep(1.15,1.40,a)*(1.0-smoothstep(1.85,2.15,a))
	var hall := smoothstep(30.0,40.0,depth)*(1.0-smoothstep(65.0,80.0,depth))
	var north := smoothstep(2.45,2.70,a)*(1.0-smoothstep(3.15,3.40,a))
	var recess := smoothstep(55.0,65.0,depth)*(1.0-smoothstep(75.0,85.0,depth))
	return 62.0*east*hall+28.0*north*recess

static func point(abyss: ShoreAbyss, angle: float, depth: float) -> Vector3:
	return abyss.excavated_point(angle,depth)+Vector3(sin(angle),0,-cos(angle))*offset(angle,depth)
