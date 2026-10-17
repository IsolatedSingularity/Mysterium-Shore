extends Node3D
## Surveyed retention pocket: real terrain triangles bound the free surface.
const Site = preload("res://src/world/coastal_drainage.gd")
var sites: Array[Vector3] = []
var material: ShaderMaterial
var runoff_material: ShaderMaterial
var level := -1.08 # Antecedent rain in the already wet opening, not a dry-start claim.
var spill := Site.LEVEL
var inflow := 0.0
var overflow := 0.0
var pool_area := 1.8
var _ground: ShoreGroundSurface

func build(world: Node3D) -> void:
	name="RainAccumulation"
	var terrain=world.get_node("Terrain")
	_ground=terrain.ground
	material=ShaderMaterial.new()
	material.shader=load("res://shaders/effects/rain_puddle.gdshader")
	material.set_shader_parameter("wet_sky",load("res://assets/sky/cannon_1k.hdr"))
	material.set_shader_parameter("pool_center",Site.CENTER)
	material.set_shader_parameter("water_level",level)
	var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count:=0
	for tri in terrain.drainage_triangles:
		var center: Vector3=(tri[0]+tri[1]+tri[2])/3.0
		if absf(center.x-Site.CENTER.x)>1.2 or absf(center.z-Site.CENTER.y)>1.6: continue
		var clipped: Array[Vector3]=[]
		for k in 3:
			var a: Vector3=tri[k];var b: Vector3=tri[(k+1)%3]
			if a.y<Site.LEVEL+0.015: clipped.append(a)
			if (a.y<Site.LEVEL+0.015)!=(b.y<Site.LEVEL+0.015):
				clipped.append(a.lerp(b,(Site.LEVEL+0.015-a.y)/(b.y-a.y)))
		for k in range(1,clipped.size()-1):
			# Terrain is double-sided. Its inherited triangle order faces down in
			# Godot's clockwise convention; the single-sided free surface must not.
			for p in [clipped[0],clipped[k+1],clipped[k]]:
				surface.set_normal(Vector3.UP)
				surface.set_uv2(Vector2(p.y,0.0))
				surface.add_vertex(Vector3(p.x,Site.LEVEL,p.z))
			count+=1
	if count>0:
		var node:=MeshInstance3D.new();node.name="SurveyedShinglePocket"
		node.mesh=surface.commit();node.material_override=material
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node);sites.append(Vector3(Site.CENTER.x,level,Site.CENTER.y))
	# Measure the downhill saddle along the authored outlet, using the same
	# barycentric terrain representation as roots, collision and rendered bed.
	spill=-INF
	for i in 14:
		var dx:=lerpf(-0.45,-1.3,float(i)/13.0)
		spill=maxf(spill,_ground.height(Site.CENTER.x+dx,Site.CENTER.y+Site.channel_z(dx)))
	_build_runoff()
	print("R4B_ACCUMULATION_SITES ",sites," spill=",spill," triangles=",count)

func _build_runoff() -> void:
	runoff_material=ShaderMaterial.new()
	runoff_material.shader=load("res://shaders/effects/rain_puddle.gdshader")
	runoff_material.set_shader_parameter("wet_sky",load("res://assets/sky/cannon_1k.hdr"))
	runoff_material.set_shader_parameter("runoff",true)
	runoff_material.set_shader_parameter("pool_center",Site.CENTER)
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for span in [Vector2(-3.0,-0.65),Vector2(0.6,2.6)]:
		for i in 40:
			var corners: Array[Vector3]=[]
			for side in [Vector2(0,-1),Vector2(1,-1),Vector2(0,1),Vector2(1,1)]:
				var dx:=lerpf(span.x,span.y,(float(i)+side.x)/40.0)
				var x:=Site.CENTER.x+dx
				var z: float=Site.CENTER.y+Site.channel_z(dx)+side.y*Site.channel_width(dx)
				corners.append(Vector3(x,_ground.height(x,z)+0.006,z))
			for tri in [[0,1,2],[1,3,2]]:
				for k in tri:
					var normal: Vector3=(corners[tri[1]]-corners[tri[0]]).cross(corners[tri[2]]-corners[tri[0]]).normalized()
					if normal.y<0.0: normal=-normal
					st.set_normal(normal);st.set_uv2(Vector2(corners[k].y-0.01,0.0))
					st.add_vertex(corners[k])
	var mesh:=MeshInstance3D.new();mesh.name="PocketInletAndDownhillOutlet"
	mesh.mesh=st.commit();mesh.material_override=runoff_material
	mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)

func update_rain(delta: float,rain: float,clock: float) -> void:
	# Rain up to 60 mm/h over 22 m2 exposed catchment; shallow infiltration and
	# a spill-controlled outflow. This is a bounded storage approximation, not CFD.
	inflow=rain*0.060/3600.0*22.0
	overflow=0.035*pow(maxf(0.0,level-spill),1.5)
	var infiltration:=0.000035
	var next_level:=level+(inflow-overflow-infiltration)*delta/pool_area
	# Any capacity excess is discharged, never silently removed from storage.
	if delta>0.0: overflow+=maxf(0.0,next_level-Site.LEVEL)*pool_area/delta
	level=clampf(next_level,-1.19,Site.LEVEL)
	material.set_shader_parameter("water_level",level)
	material.set_shader_parameter("rain_strength",rain)
	material.set_shader_parameter("weather_clock",clock)
	runoff_material.set_shader_parameter("rain_strength",rain)
	runoff_material.set_shader_parameter("outflow",smoothstep(0.0,0.008,level-spill))
	runoff_material.set_shader_parameter("weather_clock",clock)
	runoff_material.set_shader_parameter("wet_sky_energy",material.get_shader_parameter("wet_sky_energy"))

func contains_surface(at: Vector3) -> bool:
	var p:=Vector2(at.x,at.z)-Site.CENTER
	return absf(p.x)<1.2 and absf(p.y)<1.6 and at.y<level and _ground.height(at.x,at.z)<level
