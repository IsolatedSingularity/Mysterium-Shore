extends SceneTree
## Local profile, mesh and representative pose checks. No exhaustive R1 sweep.
var failed := false
var checks := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	checks+=1
	if not ok: failed=true; push_error("TAPER_FAIL "+message)

func run() -> void:
	seed(711)
	var tower:=ShoreLighthouse.new()
	root.add_child(tower); tower.build(); tower.set_process(false)
	seed(711)
	var baseline: Node3D=load("res://artifacts/qa/r1-taper/history/baseline_lighthouse.gd").new()
	root.add_child(baseline); baseline.build(); baseline.set_process(false)
	var h:=tower.foundation_height
	var low: float=(22500.0-28000.0)/45760.0
	var high: float=(21800.0-22500.0)/26000.0
	var max_delta:=0.0
	var max_fraction:=0.0
	var previous:=INF
	var volume_before:=0.0
	var volume_after:=0.0
	for i in 1001:
		var y:=h*i/1000.0
		var old:=28000.0+low*y
		var r:=tower._foundation_radius_at(y)
		check(is_finite(r) and r<=previous and r>=22500.0,"nonfinite, bulging or undersized foundation profile")
		if y<=h-12000: check(absf(r-old)<0.000001,"profile changed below local transition")
		max_delta=maxf(max_delta,absf(r-old)); max_fraction=maxf(max_fraction,absf(r-old)/old)
		var weight:=0.5 if i==0 or i==1000 else 1.0
		volume_before+=weight*old*old; volume_after+=weight*r*r
		previous=r
	check(tower._foundation_radius_at(0)==28000 and tower._foundation_radius_at(h)==22500,"structural endpoint radius changed")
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
		if str(path)=="ColossalLighthouseTower/LowerMasonry": continue
		var node: MeshInstance3D=new_meshes[index]
		check(node.mesh.get_surface_count()==old.mesh.get_surface_count(),"surface count changed: "+str(path))
		for surface in old.mesh.get_surface_count():
			check(node.mesh.surface_get_arrays(surface)==old.mesh.surface_get_arrays(surface),"unrelated mesh changed: "+str(path))
		unchanged_meshes+=1
	var max_attachment:=0.0
	var max_seat:=-INF
	var poses: Array=[]
	for sample in [[0.0,0.0,Vector3(-20,1.64,28),false],[0.35,0.0,Vector3(4,1.64,80),false],[0.49,0.0,Vector3(-2,1.64,90),false],[0.65,0.0,Vector3(-2,1.64,100),false],[0.85,0.0,Vector3(-2,1.64,114),false],[1.0,0.0,Vector3(-5,1.49,139),false],[1.0,0.0,Vector3(60,-109.36,245),false],[1.0,1.0,Vector3(60,-85.36,245),false],[0.0,0.0,Vector3(-5,1.49,139),true]]:
		for rig in [tower,baseline]:
			rig.finale_pressure=sample[1]; rig.persistent_red=sample[3]
			rig.update_abyss_watch(sample[0],sample[2]); rig._process(0)
		check(tower._head_pose==baseline._head_pose and tower._neck_pose==baseline._neck_pose,"crown/seat transform changed")
		check(tower._spine_poses==baseline._spine_poses and tower._spine_angles==baseline._spine_angles,"articulated motion changed")
		check(tower.rig_to_render==baseline.rig_to_render and tower._approach_offset==baseline._approach_offset,"placement/sinking changed")
		check(tower._watch_origin.global_transform==baseline._watch_origin.global_transform and tower._beacon_pivot.global_transform==baseline._beacon_pivot.global_transform,"optics changed")
		check(absf(tower._head_pose.basis.determinant()-1)<0.00001,"nonrigid crown")
		var expected: Vector3=sample[2]+(tower.landmark_position+tower._approach_offset-sample[2])*tower.render_scale+(tower._head_pose*tower._watch_origin.position)*(tower.apparent_scale*tower.render_scale)
		max_attachment=maxf(max_attachment,tower._watch_origin.global_position.distance_to(expected))
		var seat: Mesh=tower._neck.get_node("NeckStem").mesh
		var relative:=tower._head_pose.affine_inverse()*tower._neck_pose
		for v in seat.get_faces(): max_seat=maxf(max_seat,(relative*v).y)
		poses.append({"influence":sample[0],"pressure":sample[1],"eye":str(sample[2]),"red":sample[3],"identical_to_baseline":true})
	check(max_attachment<0.003,"optical attachment")
	check(max_seat<0.05,"seat above gallery")
	var result:={"pass":not failed,"checks":checks,"old_foundation_slope":low,"first_spine_slope":high,"slope_ratio":low/high,"derivatives":derivatives,"max_radius_change":max_delta,"max_radius_fraction":max_fraction,"foundation_volume_change_fraction":volume_after/volume_before-1,"foundation_triangles":faces.size()/3,"open_end_edges":boundary,"unchanged_meshes":unchanged_meshes,"max_optical_attachment_error":max_attachment,"max_seat_above_gallery":max_seat,"poses":poses}
	var file:=FileAccess.open("res://artifacts/qa/r1-taper/focused-checks.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(result,"  ")); file.close()
	print("TAPER_CHECKS_", "FAIL" if failed else "PASS", " ",JSON.stringify(result))
	tower.free(); baseline.free(); quit(2 if failed else 0)
