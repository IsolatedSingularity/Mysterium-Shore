class_name ShoreTerrain
extends Node3D

const ROAD_HALF_WIDTH := 4.25
const SEGMENT_COUNT := 128
const Z_MIN := -220.0
const Z_MAX := 260.0
const ROAD_END_Z := 142.0
const SHORE_SHADER_PATH := "res://shaders/environment/shore_ground.gdshader"

var _road_curve: Callable
var ground := ShoreGroundSurface.new()
var drainage_triangles: Array = []
const Beach := preload("res://src/world/beach_relief.gd")
const Drainage := preload("res://src/world/coastal_drainage.gd")


func build(road_curve: Callable) -> void:
	_road_curve = road_curve
	ground.road_curve=road_curve
	name = "Terrain"
	_build_landforms()
	_build_sealed_sides()
	_build_bedding()
	_build_road()
	_build_guardrail()
	_build_boundaries()
	var trail := ShoreHillRoute.new()
	add_child(trail)
	trail.build(self,_road_curve)


func _road_center(z: float) -> float:
	return float(_road_curve.call(z))


func _build_landforms() -> void:
	# More lateral bands and independent macro/micro variation prevent the coast
	# from reading as two simple extruded ribbons while keeping generation cheap.
	var shore_offsets := PackedFloat32Array([-62.0, -50.0, -41.0, -34.0, -28.0, -23.0, -18.5, -14.5, -11.0, -8.2, -6.0, -ROAD_HALF_WIDTH])
	var shore_heights := PackedFloat32Array([-7.2, -6.1, -4.9, -4.1, -3.55, -3.0, -2.35, -1.62, -0.92, -0.44, -0.18, -0.06])
	var cliff_offsets := PackedFloat32Array([ROAD_HALF_WIDTH, 5.1, 6.4, 8.0, 10.0, 12.4, 15.2, 18.8, 23.5, 29.0, 36.0, 44.0, 54.0, 66.0])
	var cliff_heights := PackedFloat32Array([-0.04, 0.24, 0.76, 1.62, 3.0, 5.25, 7.9, 10.9, 13.8, 16.4, 19.0, 21.2, 23.0, 24.0])

	var shore_mesh := _make_land_mesh(shore_offsets, shore_heights, 0.22, false)
	var cliff_mesh := _make_land_mesh(cliff_offsets, cliff_heights, 0.72, true)
	ShoreGeometry.add_static_mesh(self, "ShingleShore", shore_mesh, _make_shore_material(), true)
	var cliff_material := ShoreGeometry.make_ps1_material(Color("303a38"), Color("111d20"), 0.34, 0.18, 0.18)
	cliff_material.set_shader_parameter("rift_transition_strength", 1.0)
	ShoreGeometry.add_static_mesh(self, "CliffMass", cliff_mesh, cliff_material, true)

	# A second stepped ridge silhouette gives the inland side a large-scale form
	# that remains readable through fog without adding dense geometry.
	var ridge_offsets := PackedFloat32Array([66.0, 82.0, 120.0, 240.0, 600.0, 1800.0, 3600.0])
	var ridge_heights := PackedFloat32Array([17.0, 23.0, 28.0, 34.0, 38.0, 40.0, 40.0])
	var ridge_mesh := _make_land_mesh(ridge_offsets, ridge_heights, 1.15, true)
	var ridge_material := ShoreGeometry.make_ps1_material(Color("222e2d"), Color("0d171a"), 0.24, 0.12, 0.08)
	ridge_material.set_shader_parameter("rift_transition_strength", 1.0)
	ShoreGeometry.add_static_mesh(self, "CliffBackRidge", ridge_mesh, ridge_material, true)


func _make_shore_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = ShoreResourceCatalog.get_resource(SHORE_SHADER_PATH) as Shader
	material.set_shader_parameter("dry_stone", Vector3(0.22, 0.275, 0.285))
	material.set_shader_parameter("damp_stone", Vector3(0.045, 0.09, 0.115))
	material.set_shader_parameter("pale_pebble", Vector3(0.40, 0.44, 0.42))
	material.set_shader_parameter("rust_pebble", Vector3(0.24, 0.145, 0.105))
	return material


func _make_land_mesh(offsets: PackedFloat32Array, heights: PackedFloat32Array, noise_amount: float, cliff_side: bool) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for zi in SEGMENT_COUNT:
		var z0 := lerpf(Z_MIN, Z_MAX, float(zi) / SEGMENT_COUNT)
		var z1 := lerpf(Z_MIN, Z_MAX, float(zi + 1) / SEGMENT_COUNT)
		for xi in offsets.size() - 1:
			var end0 := ShoreGeometry.fracture_z(_road_center(142.0) + offsets[xi])
			var end1 := ShoreGeometry.fracture_z(_road_center(142.0) + offsets[xi + 1])
			for _iteration in 6:
				end0 = ShoreGeometry.fracture_z(_road_center(end0) + offsets[xi])
				end1 = ShoreGeometry.fracture_z(_road_center(end1) + offsets[xi + 1])
			z0 = lerpf(Z_MIN, end0, float(zi) / SEGMENT_COUNT)
			z1 = lerpf(Z_MIN, end0, float(zi + 1) / SEGMENT_COUNT)
			var p00 := _land_point(z0, offsets[xi], heights[xi], noise_amount, xi, cliff_side)
			var p10 := _land_point(lerpf(Z_MIN, end1, float(zi) / SEGMENT_COUNT), offsets[xi + 1], heights[xi + 1], noise_amount, xi + 1, cliff_side)
			var p01 := _land_point(z1, offsets[xi], heights[xi], noise_amount, xi, cliff_side)
			var p11 := _land_point(lerpf(Z_MIN, end1, float(zi + 1) / SEGMENT_COUNT), offsets[xi + 1], heights[xi + 1], noise_amount, xi + 1, cliff_side)
			for tri in [[p00,p01,p10],[p10,p01,p11]]:
				if not cliff_side and Drainage.intersects(tri[0],tri[1],tri[2]):
					var refined: Array=[]
					Drainage.subdivide(tri[0],tri[1],tri[2],4,refined)
					for small in refined:
						ground.add_triangle(small[0],small[1],small[2])
						ShoreGeometry.add_triangle(st,small[0],small[1],small[2])
						drainage_triangles.append(small)
				elif not cliff_side and Beach.intersects(tri[0],tri[1],tri[2]):
					var refined: Array=[]
					Beach.subdivide(tri[0],tri[1],tri[2],3,refined)
					for small in refined:
						ground.add_triangle(small[0],small[1],small[2])
						ShoreGeometry.add_triangle(st,small[0],small[1],small[2])
				else:
					ground.add_triangle(tri[0],tri[1],tri[2])
					ShoreGeometry.add_triangle(st,tri[0],tri[1],tri[2])
	st.generate_normals()
	return st.commit()


func _land_point(z: float, offset: float, _base_height: float, _amount: float, _column: int, _cliff_side: bool) -> Vector3:
	return Vector3(_road_center(z) + offset, ShoreGeometry.coast_height(offset, z), z)


func _build_road() -> void:
	var road_mesh := _make_ribbon(0.0, ROAD_HALF_WIDTH, 0.025, Z_MIN, ROAD_END_Z)
	# Physics uses the overlapping box chain below instead of a duplicate
	# triangle soup; this removes the concave seam contacts that caused floor
	# clipping and capsule snagging on the old generated ribbon.
	ShoreGeometry.add_static_mesh(self, "AsphaltBed", road_mesh, ShoreGeometry.make_ps1_material(Color("303b40"), Color("10191e"), 0.42, 0.20, 0.52), false)
	_build_road_collision_bed()
	for side in [-1.0, 1.0]:
		var spans := [Vector2(Z_MIN,17.0),Vector2(37.0,ROAD_END_Z)] if side < 0.0 else [Vector2(Z_MIN,ROAD_END_Z)]
		for span in spans:
			var shoulder_mesh := _make_ribbon(side * (ROAD_HALF_WIDTH + 0.50), 0.46, 0.052, span.x, span.y)
			ShoreGeometry.add_static_mesh(self, "ShoulderGravel", shoulder_mesh, ShoreGeometry.make_ps1_material(Color("4a5050"), Color("242c2e"), 0.46, 0.15, 0.34), true)
	for z in range(-70, int(ROAD_END_Z), 8):
		var mark_mesh := _make_road_patch(float(z), 3.65, 0.095, 0.14)
		ShoreGeometry.add_static_mesh(self, "CentreMark", mark_mesh, ShoreGeometry.make_ps1_material(Color("929e98"), Color("68746f"), 0.60, 0.08), false)


func _build_road_collision_bed() -> void:
	# The rendered ribbon is triangulated in short spans. A slightly overlapping
	# box chain gives the player one continuous, flat physics surface at every
	# span and avoids capsule tunnelling through a generated triangle seam.
	var body := StaticBody3D.new()
	body.name = "RoadCollisionBed"
	body.set_meta("footstep_surface","asphalt")
	add_child(body)
	var segments := 64
	for index in segments:
		var z0 := lerpf(Z_MIN, ROAD_END_Z, float(index) / segments)
		var z1 := lerpf(Z_MIN, ROAD_END_Z, float(index + 1) / segments)
		var center_z := (z0 + z1) * 0.5
		var tangent := Vector3(_road_center(z1) - _road_center(z0), 0.0, z1 - z0)
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = Vector3(ROAD_HALF_WIDTH * 2.0 + 0.18, 0.24, tangent.length() + (0.0 if index == segments - 1 else 0.45))
		collider.shape = shape
		collider.position = Vector3(_road_center(center_z), -0.095, center_z)
		collider.rotation.y = atan2(tangent.x, tangent.z)
		body.add_child(collider)


func _make_ribbon(offset: float, half_width: float, y: float, z_start: float, z_end: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := maxi(8, int(SEGMENT_COUNT * (z_end - z_start) / (Z_MAX - Z_MIN)))
	for i in segments:
		var z0 := lerpf(z_start, z_end, float(i) / segments)
		var z1 := lerpf(z_start, z_end, float(i + 1) / segments)
		var p00 := Vector3(_road_center(z0) + offset - half_width, y, z0)
		var p10 := Vector3(_road_center(z0) + offset + half_width, y, z0)
		var p01 := Vector3(_road_center(z1) + offset - half_width, y, z1)
		var p11 := Vector3(_road_center(z1) + offset + half_width, y, z1)
		ShoreGeometry.add_triangle(st, p00, p01, p10)
		ShoreGeometry.add_triangle(st, p10, p01, p11)
	st.generate_normals()
	return st.commit()


func _make_road_patch(z: float, length: float, y: float, half_width: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z0 := z - length * 0.5
	var z1 := z + length * 0.5
	var x0 := _road_center(z0)
	var x1 := _road_center(z1)
	ShoreGeometry.add_triangle(st, Vector3(x0 - half_width, y, z0), Vector3(x1 - half_width, y, z1), Vector3(x0 + half_width, y, z0))
	ShoreGeometry.add_triangle(st, Vector3(x0 + half_width, y, z0), Vector3(x1 - half_width, y, z1), Vector3(x1 + half_width, y, z1))
	st.generate_normals()
	return st.commit()


func _build_guardrail() -> void:
	var rail_offset := -ROAD_HALF_WIDTH - 0.72
	for height in [0.78, 1.06]:
		for span in [Vector2(Z_MIN + 5.0, 17.0), Vector2(37.0, ROAD_END_Z - 3.0)]:
			var rail_mesh := _make_vertical_ribbon(rail_offset, height, 0.13, span.x, span.y)
			ShoreGeometry.add_static_mesh(self, "WeatheredRail", rail_mesh, ShoreGeometry.make_ps1_material(Color("627078"), Color("313b40"), 2.5, 0.08, 0.35), false)
	for z in range(-68, int(ROAD_END_Z - 3.0), 4):
		if z > 17 and z < 37:
			continue
		var post := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.075
		mesh.bottom_radius = 0.09
		mesh.height = 1.18
		mesh.radial_segments = 6
		post.mesh = mesh
		post.position = Vector3(_road_center(float(z)) + rail_offset, 0.56, float(z))
		post.material_override = ShoreGeometry.make_ps1_material(Color("56636a"), Color("2c353a"), 2.2, 0.10)
		add_child(post)
	for z in range(-70, int(ROAD_END_Z - 3.0), 6):
		if z > 14 and z < 40:
			continue
		ShoreGeometry.add_box_collider(self, "GuardrailCollider", Vector3(_road_center(float(z)) + rail_offset, 0.7, float(z)), Vector3(0.35, 1.4, 6.2))


func _make_vertical_ribbon(offset: float, y_center: float, half_height: float, z_start: float, z_end: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := 96
	for i in segments:
		var z0 := lerpf(z_start, z_end, float(i) / segments)
		var z1 := lerpf(z_start, z_end, float(i + 1) / segments)
		var a := Vector3(_road_center(z0) + offset, y_center - half_height, z0)
		var b := Vector3(_road_center(z0) + offset, y_center + half_height, z0)
		var c := Vector3(_road_center(z1) + offset, y_center - half_height, z1)
		var d := Vector3(_road_center(z1) + offset, y_center + half_height, z1)
		ShoreGeometry.add_triangle(st, a, c, b)
		ShoreGeometry.add_triangle(st, b, c, d)
	st.generate_normals()
	return st.commit()


func _build_boundaries() -> void:
	# Actual exposed rock faces contain the reachable island. Their visible mesh
	# IS their collider, including the storm fall behind spawn.
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 80:
		var z0 := -89.0+float(i)*2.9
		var z1 := z0+2.9
		if z1>ShoreGeometry.fracture_z(_road_center(z1)+87.0): break
		var x0 := _road_center(z0)+86.0+sin(z0*0.07)*3.0
		var x1 := _road_center(z1)+86.0+sin(z1*0.07)*3.0
		var a := Vector3(x0,ground.height(x0,z0)-2.0,z0)
		var b := Vector3(x1,ground.height(x1,z1)-2.0,z1)
		var c := a+Vector3(2.0,23.0+sin(z0*0.23)*3.0,0)
		var d := b+Vector3(2.0,23.0+sin(z1*0.23)*3.0,0)
		ShoreGeometry.add_triangle(st,a,c,b); ShoreGeometry.add_triangle(st,b,c,d)
		ShoreGeometry.add_triangle(st,c,c+Vector3(30,-16,0),d)
		ShoreGeometry.add_triangle(st,d,c+Vector3(30,-16,0),d+Vector3(30,-16,0))
	# The landslide continues to the sea floor, so swimming around the road end
	# still encounters the same visible headland rather than a hidden box.
	for i in 36:
		var offset := -90.0+i*5.0
		var a := Vector3(_road_center(-76)+offset,ShoreGeometry.coast_height(offset,-76)-8.0,-77)
		var b := Vector3(a.x+5.0,ShoreGeometry.coast_height(offset+5,-76)-8.0,-77)
		var peak := 15.0+sin(i*1.71)*2.0
		var c := Vector3(a.x,maxf(peak,a.y+24.0),-79-sin(i*1.3))
		var d := Vector3(b.x,maxf(peak+sin(i),b.y+24.0),-79-sin((i+1)*1.3))
		ShoreGeometry.add_triangle(st,a,c,b); ShoreGeometry.add_triangle(st,b,c,d)
		ShoreGeometry.add_triangle(st,c,c+Vector3(0,-4,-25),d)
		ShoreGeometry.add_triangle(st,d,c+Vector3(0,-4,-25),d+Vector3(0,-4,-25))
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"StormBrokenHeadland",st.commit(),ShoreGeometry.make_ps1_material(Color("35403c"),Color("142324"),0.4,0,0.38),true)
	# Rubble toes make the large scar read as a collapse, with no false doorway.
	for i in 9:
		var stone := PrismMesh.new(); stone.size=Vector3(3.6,3.0+sin(i)*1.2,5.0)
		var node := ShoreGeometry.add_static_mesh(self,"RoadfallRubble",stone,ShoreGeometry.make_ps1_material(Color("3a4541"),Color("18292a"),0.6,0,0.4),true)
		node.position=Vector3(_road_center(-72)+(i-4)*2.3,0.7,-74+sin(i*2.4)*1.2)
		node.rotation.y=i*0.71


func _build_sealed_sides() -> void:
	# Close the submerged coast and the land's back/side faces. These are real
	# surfaces, so retreating cannot expose the ocean through a paper-thin island.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for offset in [-62.0, 3600.0]:
		var end := ShoreGeometry.fracture_z(_road_center(142.0) + offset)
		for _iteration in 6:
			end = ShoreGeometry.fracture_z(_road_center(end) + offset)
		for i in SEGMENT_COUNT:
			var z0 := lerpf(Z_MIN, end, float(i) / SEGMENT_COUNT)
			var z1 := lerpf(Z_MIN, end, float(i+1) / SEGMENT_COUNT)
			var a := _land_point(z0,offset,0,0,0,false)
			var b := _land_point(z1,offset,0,0,0,false)
			var c := Vector3(a.x,-2700,a.z)
			var d := Vector3(b.x,-2700,b.z)
			ShoreGeometry.add_triangle(st,a,c,b)
			ShoreGeometry.add_triangle(st,b,c,d)
	for i in 128:
		var x0 := lerpf(-62.0,3600.0,float(i)/128.0)
		var x1 := lerpf(-62.0,3600.0,float(i+1)/128.0)
		var a := _land_point(Z_MIN,x0,0,0,0,false)
		var b := _land_point(Z_MIN,x1,0,0,0,false)
		ShoreGeometry.add_triangle(st,a,b,Vector3(a.x,-2700,a.z))
		ShoreGeometry.add_triangle(st,b,Vector3(b.x,-2700,b.z),Vector3(a.x,-2700,a.z))
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"SealedCoastalMass",st.commit(),ShoreGeometry.make_ps1_material(Color("303a38"),Color("111d20"),0.34,0.0),true)


func _build_bedding() -> void:
	# Long, embedded outcrops all follow the same tilted geological bedding.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for offset in [-13.0,-25.0,14.0,27.0]:
		for i in 90:
			var z0 := -65.0 + float(i)*2.1
			var z1 := z0 + 2.1
			for side in 2:
				var a := _bedding_point(offset,z0,float(side))
				var b := _bedding_point(offset,z0,float(side+1))
				var c := _bedding_point(offset,z1,float(side))
				var d := _bedding_point(offset,z1,float(side+1))
				ShoreGeometry.add_triangle(st,a,c,b)
				ShoreGeometry.add_triangle(st,b,c,d)
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ContinuousSlateOutcrops",st.commit(),ShoreGeometry.make_ps1_material(Color("35474b"),Color("162629"),0.5,0.0,0.4),true)

func _bedding_point(offset: float,z: float,column: float) -> Vector3:
	var x := offset + sin(z*0.018)*3.0 + (column-1.0)*2.0
	var height := ShoreGeometry.coast_height(x,z)
	var crest := pow(maxf(0.0,sin(z*0.12+offset)*sin(z*0.047-offset)),2.0)*0.42
	crest *= smoothstep(-65.0,-53.0,z) * (1.0-smoothstep(112.0,124.0,z))
	if offset < 0.0:
		crest *= smoothstep(6.0,12.0,absf(z-28.0))
	height += crest if column == 1.0 else -0.35
	return Vector3(_road_center(z)+x,height,z)
