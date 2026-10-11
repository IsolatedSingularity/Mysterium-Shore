extends SceneTree
## Heavy silhouette profile and preserved geometry/pose checks, against a8f221f.
var failed := false
var checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failed=true; push_error("TAPER_FAIL "+message)

func joint_ring(mesh: MeshInstance3D, height: float, transform: Transform3D) -> Array[Vector3]:
	var points: Array[Vector3]=[]
	for vertex in mesh.mesh.get_faces():
		if absf(vertex.y-height)<0.01 and not points.has(vertex): points.append(vertex)
	points.sort_custom(func(a: Vector3,b: Vector3) -> bool: return atan2(a.z,a.x)<atan2(b.z,b.x))
	var result: Array[Vector3]=[]
	for vertex in points: result.append(transform*vertex)
	return result

func contour_gap(a: Array[Vector3], b: Array[Vector3]) -> float:
	var maximum:=0.0
	for point in a:
		var closest:=INF
		for i in b.size():
			var edge:=b[(i+1)%b.size()]-b[i]
			var fraction:=clampf((point-b[i]).dot(edge)/edge.length_squared(),0,1)
			closest=minf(closest,point.distance_to(b[i]+fraction*edge))
		maximum=maxf(maximum,closest)
	return maximum

func seam_normal_error(lower: MeshInstance3D, upper: MeshInstance3D, height: float, upper_pose: Transform3D) -> float:
	var a:=lower.mesh.surface_get_arrays(0)
	var b:=upper.mesh.surface_get_arrays(0)
	var maximum:=0.0
	for i in a[Mesh.ARRAY_VERTEX].size():
		var vertex: Vector3=a[Mesh.ARRAY_VERTEX][i]
		if absf(vertex.y-height)>0.01: continue
		var point: Vector3=lower.transform*vertex
		# Flat facets duplicate a corner with two different normals. Compare the
		# corresponding normal within the coincident corner's normal set.
		var normal_error:=INF
		for j in b[Mesh.ARRAY_VERTEX].size():
			var other: Vector3=b[Mesh.ARRAY_VERTEX][j]
			if absf(other.y)>0.01: continue
			var distance: float=point.distance_to(upper_pose*other)
			if distance<0.02:
				var normal: Vector3=upper_pose.basis*b[Mesh.ARRAY_NORMAL][j]
				normal_error=minf(normal_error,(lower.basis*a[Mesh.ARRAY_NORMAL][i]-normal).length())
		maximum=maxf(maximum,normal_error)
	return maximum

func run() -> void:
	seed(711)
	var tower:=ShoreLighthouse.new()
	root.add_child(tower); tower.build(); tower.set_process(false)
	seed(711)
	var baseline: Node3D=load("res://artifacts/qa/r1-heavy-taper/history/baseline_lighthouse.gd").new()
	root.add_child(baseline); baseline.build(); baseline.set_process(false)
	var h:=tower.foundation_height
	var low: float=(baseline._body_radius(0)-baseline.foundation_radius)/h
	var high: float=(tower._body_radius(1)-tower._body_radius(0))/tower.spine_length
	var total_height: float=h+tower.SPINE_SECTIONS*tower.spine_length
	var target_slope: float=(baseline._body_radius(8)-baseline.foundation_radius)/total_height
	var max_delta:=0.0
	var max_fraction:=0.0
	var previous:=INF
	var volume_before:=0.0
	var volume_after:=0.0
	for i in 1001:
		var y:=total_height*i/1000.0
		var r: float=tower._foundation_radius_at(y) if y<=h else body_at(tower,y-h)
		var old: float=baseline._foundation_radius_at(y) if y<=h else body_at(baseline,y-h)
		check(is_finite(r) and r<=previous and r>=15000.0,"nonfinite, bulging or undersized body")
		check(absf(r-(28000.0+target_slope*y))<0.01,"secondary axial slope in heavy taper")
		check(r>=old-0.01,"body has been slimmed")
		max_delta=maxf(max_delta,absf(r-old)); max_fraction=maxf(max_fraction,absf(r-old)/old)
		var weight:=0.5 if i==0 or i==1000 else 1.0
		volume_before+=weight*old*old; volume_after+=weight*r*r
		previous=r
	check(tower.foundation_radius==baseline.foundation_radius and tower._body_radius(8)==baseline._body_radius(8),"base or upper endpoint changed")
	check(tower.foundation_height==baseline.foundation_height and tower.spine_length==baseline.spine_length,"axial dimensions changed")
	var derivatives: Array=[]
	for y in [h-12000,h-500,h]:
		var left: float=(tower._foundation_radius_at(y)-tower._foundation_radius_at(y-1.0))
		var right: float=(tower._foundation_radius_at(y+1.0)-tower._foundation_radius_at(y)) if y<h else high
		check(absf(left-right)<0.00005,"radial tangent discontinuity")
		derivatives.append({"height":y,"left":left,"right":right})
	var profile:=tower._foundation_profile()
	check(absf((profile[-1].y-profile[-2].y)/(profile[-1].x-profile[-2].x)-high)<0.00001,"last mesh edge does not meet first spine slope")
	var mesh: Mesh=tower._rig.get_node("LowerMasonry").mesh
	var faces:=mesh.get_faces()
	var arrays:=mesh.surface_get_arrays(0)
	var old_arrays: Array=baseline._rig.get_node("LowerMasonry").mesh.surface_get_arrays(0)
	for attribute in [Mesh.ARRAY_INDEX]:
		check(arrays[attribute]==old_arrays[attribute],"profile repair changed foundation topology")
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var uv: PackedVector2Array=arrays[Mesh.ARRAY_TEX_UV]
	var edges: Dictionary={}
	for i in range(0,faces.size(),3):
		var a:=faces[i]; var b:=faces[i+1]; var c:=faces[i+2]
		check(a.is_finite() and b.is_finite() and c.is_finite(),"nonfinite vertex")
		var cross: Vector3=(b-a).cross(c-a)
		check(cross.length_squared()>1.0 and cross.dot(Vector3(a.x,0,a.z))>0,"degenerate or inward triangle")
		for pair in [[a,b],[b,c],[c,a]]:
			var key: String=str(pair[0])+"|"+str(pair[1]) if str(pair[0])<str(pair[1]) else str(pair[1])+"|"+str(pair[0])
			edges[key]=int(edges.get(key,0))+1
	var boundary:=0
	for edge in edges:
		check(edges[edge] in [1,2],"nonmanifold mesh edge")
		if edges[edge]==1: boundary+=1
	check(boundary==64,"unexpected open mesh edges; only two original open end rings allowed")
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	for i in vertices.size():
		check(normals[i].is_finite() and absf(normals[i].length()-1)<0.00001,"invalid mesh normal")
		check(uv[i]==Vector2(vertices[i].x,vertices[i].y),"paint coordinate changed")
	var unchanged_meshes:=0
	var old_meshes: Array=baseline.find_children("*","MeshInstance3D",true,false)
	var new_meshes: Array=tower.find_children("*","MeshInstance3D",true,false)
	check(old_meshes.size()==new_meshes.size(),"mesh node count changed")
	for index in old_meshes.size():
		var old: MeshInstance3D=old_meshes[index]
		var path: NodePath=baseline.get_path_to(old)
		if str(path)=="ColossalLighthouseTower/LowerMasonry" or str(path).contains("/SpineSection") or str(path).contains("/SpineSocket"): continue
		var node: MeshInstance3D=new_meshes[index]
		check(node.mesh.get_surface_count()==old.mesh.get_surface_count(),"surface count changed: "+str(path))
		for surface in old.mesh.get_surface_count():
			check(node.mesh.surface_get_arrays(surface)==old.mesh.surface_get_arrays(surface),"unrelated mesh changed: "+str(path))
		unchanged_meshes+=1
	var max_attachment:=0.0
	var max_seat:=-INF
	var poses: Array=[]
	var max_joint_gap:=0.0
	var old_joint_gap:=0.0
	var max_normal_error:=0.0
	for sample in [[0.0,0.0,Vector3(-20,1.64,28),false],[0.35,0.0,Vector3(4,1.64,80),false],[0.49,0.0,Vector3(-2,1.64,90),false],[0.65,0.0,Vector3(-2,1.64,100),false],[0.85,0.0,Vector3(-2,1.64,114),false],[1.0,0.0,Vector3(-5,1.49,139),false],[1.0,0.0,Vector3(60,-109.36,245),false],[1.0,1.0,Vector3(60,-85.36,245),false],[0.0,0.0,Vector3(-5,1.49,139),true]]:
		for rig in [tower,baseline]:
			rig.finale_pressure=sample[1]; rig.persistent_red=sample[3]
			rig.update_abyss_watch(sample[0],sample[2]); rig._process(0)
		var lower: MeshInstance3D=tower._rig.get_node("LowerMasonry")
		var first: MeshInstance3D=tower._spine[0].get_node("SpineSection0")
		var lower_ring:=joint_ring(lower,h,lower.transform)
		var first_ring:=joint_ring(first,0,tower._spine_poses[0])
		check(lower_ring.size()==32 and first_ring.size()==32,"junction topology changed")
		var gap:=maxf(contour_gap(lower_ring,first_ring),contour_gap(first_ring,lower_ring))
		max_joint_gap=maxf(max_joint_gap,gap)
		check(gap<0.02,"actual mating polygon discontinuity")
		var old_ring:=joint_ring(lower,h,Transform3D.IDENTITY)
		old_joint_gap=maxf(old_joint_gap,maxf(contour_gap(old_ring,first_ring),contour_gap(first_ring,old_ring)))
		max_normal_error=maxf(max_normal_error,seam_normal_error(lower,first,h,tower._spine_poses[0]))
		check(lower.basis.is_equal_approx(lower.basis.orthonormalized()),"foundation no longer rigid")
		check(tower._head_pose==baseline._head_pose and tower._neck_pose==baseline._neck_pose,"crown/seat transform changed")
		check(tower._spine_poses==baseline._spine_poses and tower._spine_angles==baseline._spine_angles,"articulated motion changed")
		check(tower.rig_to_render==baseline.rig_to_render and tower._approach_offset==baseline._approach_offset,"placement/sinking changed")
		# The precision repair changes rounded global bits, not attachment semantics.
		# Preserve the authored socket exactly; the independent ideal below retains
		# the strict 3 mm rendered bound. Full-domain beam aim/source checks live in
		# test_horror_direction and test_lighthouse_precision.
		check(tower._watch_origin.transform==baseline._watch_origin.transform and tower._beacon_pivot.position==baseline._beacon_pivot.position,"optical attachment semantics changed")
		check(absf(tower._head_pose.basis.determinant()-1)<0.00001,"nonrigid crown")
		var expected: Vector3=sample[2]+(tower.landmark_position+tower._approach_offset-sample[2])*tower.render_scale+(tower._head_pose*tower._watch_origin.position)*(tower.apparent_scale*tower.render_scale)
		max_attachment=maxf(max_attachment,tower._watch_origin.global_position.distance_to(expected))
		var seat: Mesh=tower._neck.get_node("NeckStem").mesh
		var relative:=tower._head_pose.affine_inverse()*tower._neck_pose
		for v in seat.get_faces(): max_seat=maxf(max_seat,(relative*v).y)
		poses.append({"influence":sample[0],"pressure":sample[1],"eye":str(sample[2]),"red":sample[3],"identical_to_baseline":true})
	check(old_joint_gap>100,"negative control failed to expose old junction")
	check(max_normal_error<0.0001,"junction tangent-plane mismatch")
	check(max_attachment<0.003,"optical attachment")
	check(max_seat<0.05,"seat above gallery")
	var result:={"pass":not failed,"checks":checks,"old_joint_gap":old_joint_gap,"max_joint_gap":max_joint_gap,"max_normal_error":max_normal_error,"old_foundation_slope":low,"first_spine_slope":high,"previous_foundation_to_first_slope_ratio":low/((baseline._body_radius(1)-baseline._body_radius(0))/baseline.spine_length),"candidate_slope":target_slope,"derivatives":derivatives,"max_radius_change":max_delta,"max_radius_fraction":max_fraction,"foundation_and_spine_volume_change_fraction":volume_after/volume_before-1,"foundation_triangles":faces.size()/3,"open_end_edges":boundary,"unchanged_meshes":unchanged_meshes,"max_optical_attachment_error":max_attachment,"max_seat_above_gallery":max_seat,"poses":poses}
	var file:=FileAccess.open("res://artifacts/qa/r1-heavy-taper/focused-checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  ")); file.close()
	print("HEAVY_TAPER_CHECKS_", "FAIL" if failed else "PASS", " ",JSON.stringify(result))
	tower.free(); baseline.free(); ShoreResourceCatalog.clear_for_tests(); quit(2 if failed else 0)

func body_at(tower: Node3D, height: float) -> float:
	var section: int=mini(int(height/tower.spine_length),tower.SPINE_SECTIONS-1)
	return lerpf(tower._body_radius(section),tower._body_radius(section+1),(height-section*tower.spine_length)/tower.spine_length)
