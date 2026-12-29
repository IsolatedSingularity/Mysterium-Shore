extends SceneTree
class Recorder extends "res://src/world/hill_route.gd":
	var flights: Array=[]
	var landings: Array=[]
	var guards: Array=[]
	var spans: Array=[]
	var bearing_owners: Array=[]
	var owner_kind:="other"
	var owner_index:=-1
	func _flight(a: Vector3,b: Vector3,s: float,e: float) -> void:
		owner_kind="flight";owner_index=flights.size()
		flights.append({"a":a,"b":b,"start_flat":s,"end_flat":e})
		super._flight(a,b,s,e)
		owner_kind="other";owner_index=-1
	func _landing(at: Vector3,size: Vector2,terrace: bool) -> void:
		owner_kind="landing";owner_index=landings.size()
		landings.append({"at":at,"size":size,"earth_fill":terrace})
		super._landing(at,size,terrace)
		owner_kind="other";owner_index=-1
	func _guard(a: Vector3,b: Vector3) -> void:
		guards.append({"a":a,"b":b})
		super._guard(a,b)
	func _deck_span(a: Vector3,b: Vector3,side: Vector3,flat: bool=true) -> void:
		spans.append({"a":a,"b":b,"side":side,"flat":flat})
		super._deck_span(a,b,side,flat)
	func _bearing(at: Vector3) -> void:
		bearing_owners.append({"kind":owner_kind,"index":owner_index})
		super._bearing(at)
var foliage: Array=[]
var terrain: ShoreTerrain
func _initialize() -> void:run.call_deferred()
func run() -> void:
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	terrain=game.get_node("ShoreWorld/Terrain")
	var actual: ShoreHillRoute=terrain.get_node("HillMaintenanceSteps")
	var recorder:=Recorder.new();recorder.build(terrain,game._world.road_center)
	assert(recorder.route==actual.route and recorder.bearings==actual.bearings,"Instrumented build differs from actual scene")
	var bearings=[]
	for i in recorder.bearings.size():
		var b: Dictionary=recorder.bearings[i].duplicate()
		b.merge(recorder.bearing_owners[i]);b["exposed"]=b.top-b.ground
		var corner_burial=[]
		for dx in [-0.095,0.095]:
			for dz in [-0.095,0.095]:corner_burial.append(terrain.ground.height(b.x+dx,b.z+dz)-b.bottom)
		b["corner_embed_depths"]=corner_burial;bearings.append(b)
	var flights=[]
	for i in recorder.flights.size():
		var f: Dictionary=recorder.flights[i].duplicate();var a: Vector3=f.a;var b: Vector3=f.b
		var flat:=Vector3(b.x-a.x,0,b.z-a.z);var length:=flat.length();var run: float=length-f.start_flat-f.end_flat
		var count:=maxi(ceili(run/0.38),ceili(absf(b.y-a.y)/0.19))
		f.merge({"id":i,"horizontal_run":length,"sloping_run":run,"rise":b.y-a.y,"tread_count":count,"riser_count":count if absf(b.y-a.y)>0.00001 else 0,"individual_rise":absf(b.y-a.y)/count,"tread_going":run/count,"physical_board_depth":run/count+0.018,"twice_rise_plus_going":(2*absf(b.y-a.y)+run)/count,"slope_degrees":rad_to_deg(atan2(absf(b.y-a.y),run))})
		var contacts=[];var side:=flat.normalized().cross(Vector3.UP)
		for k in count:
			var t:=(k+0.5)/count;var at: Vector3=a+flat.normalized()*(f.start_flat+t*run)
			var top:=lerpf(a.y,b.y,(k+1.0)/count)
			for lane in [-1.35,0.0,1.35]:
				var v: Vector3=at+side*lane;var ground:=terrain.ground.height(v.x,v.z)
				contacts.append({"tread":k,"lane":lane,"top_clearance":top-ground,"bottom_clearance":top-0.16-ground})
		f["contacts"]=contacts;f["a"]=vec(a);f["b"]=vec(b);flights.append(f)
	var landings=[]
	for i in recorder.landings.size():
		var l: Dictionary=recorder.landings[i].duplicate();var at: Vector3=l.at;var size: Vector2=l.size
		var contacts=[];var edges=[]
		for x in 11:
			for z in 11:
				var p:=at+Vector3((x/10.0-0.5)*size.x,0,(z/10.0-0.5)*size.y)
				contacts.append(at.y-terrain.ground.height(p.x,p.z))
		for edge in 4:
			for k in 20:
				var t:=(k+0.5)/20.0
				var p:=at+Vector3((-0.5 if edge==0 else 0.5)*size.x,0,(t-0.5)*size.y) if edge<2 else at+Vector3((t-0.5)*size.x,0,(-0.5 if edge==2 else 0.5)*size.y)
				var guarded:=false;var portal:=false
				for g in recorder.guards:
					if Geometry3D.get_closest_point_to_segment(p,g.a,g.b).distance_to(p)<0.3:guarded=true;break
				for span in recorder.spans:
					var closest:=Geometry3D.get_closest_point_to_segment(p,span.a,span.b)
					if absf(closest.y-p.y)<0.25 and Vector2(closest.x-p.x,closest.z-p.z).length()<1.4:portal=true;break
				edges.append({"edge":edge,"t":t,"guarded":guarded,"walkway_connection":portal,"drop":at.y-terrain.ground.height(p.x,p.z)})
		l["id"]=i;l["at"]=vec(at);l["size"]=[size.x,size.y];l["top_clearances"]=contacts;l["edge_samples"]=edges;landings.append(l)
	_collect_foliage(game.get_node("ShoreWorld/Props"))
	assert(not foliage.is_empty(),"Foliage measurement requires the normal renderer and imported meshes")
	var sightlines=[]
	for j in actual.route.size()-1:
		var a:=actual.route[j];var b:=actual.route[j+1]
		if a.distance_to(b)<0.1:continue
		for t in [0.25,0.5,0.75]:
			var p:=a.lerp(b,t)+Vector3.UP*1.5
			for forward in [true,false]:
				var target: Vector3=(b if forward else a)+Vector3.UP*0.2
				if p.distance_to(target)>8:target=p+(target-p).normalized()*8
				var hit:=_foliage_hit(p,target)
				sightlines.append({"segment":j,"t":t,"direction":"ascent" if forward else "return","from":vec(p),"to":vec(target),"occlusion":hit})
	var out="res://artifacts/reconciliation/construction-survey.json"
	FileAccess.open(out,FileAccess.WRITE).store_string(JSON.stringify({"flights":flights,"landings":landings,"bearings":bearings,"guards":recorder.guards,"route":Array(actual.route).map(func(v):return vec(v)),"foliage_sightlines":sightlines,"foliage_instances":foliage.size(),"method":"Exact installed-source build, recorder off-tree; actual scene route/bearings equality asserted. Foliage triangle rays use authored rest pose and alpha texture threshold 0.4; wind displacement is not simulated. No runtime source or geometry edits.","engine":Engine.get_version_info()},"  "))
	recorder.free()
	print("SURVEY_PASS flights=",flights.size()," bearings=",bearings.size()," sightlines=",sightlines.size())
	await game._quit_cleanly(0)
func vec(v: Vector3) -> Array:return [v.x,v.y,v.z]
func _collect_foliage(props: Node) -> void:
	var meshes: Dictionary={}
	for node in props.get_children():
		if not node is MultiMeshInstance3D:continue
		print("FOLIAGE_BATCH ",node.name," count= ",node.multimesh.instance_count)
		if not "Pine" in node.name:continue
		var mm: MultiMesh=node.multimesh;var mesh: Mesh=mm.mesh
		var key:=mesh.get_rid().get_id()
		if not meshes.has(key):
			var surfaces=[]
			for k in mesh.get_surface_count():
				var ar:=mesh.surface_get_arrays(k);var mat: ShaderMaterial=mesh.surface_get_material(k)
				var tex: Texture2D=mat.get_shader_parameter("albedo_texture");var img: Image=tex.get_image() if tex else null
				if img and img.is_compressed():img.decompress()
				surfaces.append({"vertices":ar[Mesh.ARRAY_VERTEX],"indices":ar[Mesh.ARRAY_INDEX],"uv":ar[Mesh.ARRAY_TEX_UV],"image":img})
			meshes[key]=surfaces
		for i in mm.instance_count:
			var pose: Transform3D=node.global_transform*mm.get_instance_transform(i)
			if pose.origin.x<0 or pose.origin.x>85 or pose.origin.z<45 or pose.origin.z>130:continue
			foliage.append({"name":str(node.name)+":"+str(i),"inverse":pose.affine_inverse(),"bounds":mesh.get_aabb(),"surfaces":meshes[key]})
func _foliage_hit(a: Vector3,b: Vector3) -> Dictionary:
	for instance in foliage:
		var start: Vector3=instance.inverse*a;var end: Vector3=instance.inverse*b
		if instance.bounds.intersects_segment(start,end)==null:continue
		for surface in instance.surfaces:
			var v: PackedVector3Array=surface.vertices;var ids: PackedInt32Array=surface.indices
			for k in range(0,ids.size(),3):
				var p:=v[ids[k]];var q:=v[ids[k+1]];var r:=v[ids[k+2]]
				var hit=Geometry3D.segment_intersects_triangle(start,end,p,q,r)
				if hit==null:continue
				if surface.image:
					var u:=q-p;var z:=r-p;var h: Vector3=hit-p
					var den:=u.dot(u)*z.dot(z)-u.dot(z)*u.dot(z)
					if absf(den)<0.000001:continue
					var beta:=(h.dot(u)*z.dot(z)-h.dot(z)*u.dot(z))/den
					var gamma:=(h.dot(z)*u.dot(u)-h.dot(u)*u.dot(z))/den
					var uv: Vector2=surface.uv[ids[k]]*(1-beta-gamma)+surface.uv[ids[k+1]]*beta+surface.uv[ids[k+2]]*gamma
					var img: Image=surface.image
					if img.get_pixel(int(fposmod(uv.x,1)*img.get_width()),int(fposmod(uv.y,1)*img.get_height())).a<0.4:continue
				return {"tree":instance.name,"rest_pose_alpha_tested":true}
	return {}
