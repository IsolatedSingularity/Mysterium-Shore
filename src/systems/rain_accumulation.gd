extends Node3D
## Small pools admitted only where the existing triangle surface has a closed low.
var sites: Array[Vector3] = []
var material: ShaderMaterial
func build(world: Node3D) -> void:
	name="RainAccumulation"
	var ground=world.get_node("Terrain").ground
	material=ShaderMaterial.new()
	material.shader=load("res://shaders/effects/rain_puddle.gdshader")
	for z in range(-55,121,2):
		if sites.size()>=3: break
		for offset in range(-27,-9):
			var x: float=world.road_center(z)+offset
			var low: float=ground.height(x,z)
			if low < -2.1: continue # Never cover the preserved tidal interface.
			var spill := INF
			for i in 16:
				var angle := float(i)*TAU/16.0
				spill=minf(spill,ground.height(x+cos(angle)*0.8,z+sin(angle)*0.8))
			if spill-low<0.025: continue
			var at := Vector3(x,minf(spill-0.008,low+0.045),z)
			var near := false
			for existing in sites:
				if existing.distance_to(at)<6.0: near=true
			if near: continue
			var surface := SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
			var count := 0
			for iz in 10:
				for ix in 10:
					var corners: Array[Vector3]=[]
					for step in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,1)]:
						var p := at+Vector3((ix+step.x-5)*0.14,0,(iz+step.y-5)*0.14)
						p.y=ground.height(p.x,p.z)
						corners.append(p)
					for tri in [[0,2,1],[1,2,3]]:
						var clipped: Array[Vector3]=[]
						for k in 3:
							var a: Vector3=corners[tri[k]];var b: Vector3=corners[tri[(k+1)%3]]
							if a.y<at.y: clipped.append(Vector3(a.x,at.y,a.z))
							if (a.y<at.y)!=(b.y<at.y):
								var cross_point := a.lerp(b,(at.y-a.y)/(b.y-a.y)); clipped.append(cross_point)
						for k in range(1,clipped.size()-1):
							for p in [clipped[0],clipped[k],clipped[k+1]]:
								surface.set_normal(Vector3.UP);surface.add_vertex(p)
							count+=1
			if count>0:
				var node := MeshInstance3D.new();node.name="TerrainDepressionPool"
				node.mesh=surface.commit();node.material_override=material
				node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(node);sites.append(at)
			if sites.size()>=3: break
	print("R4B_ACCUMULATION_SITES ",sites)
