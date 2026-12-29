extends Node3D

## A continuous maintenance gallery cut into the shaft, with a way back out.
var route_points: PackedVector3Array = []
var _stone: ShaderMaterial
var _iron: StandardMaterial3D
var _treads: StandardMaterial3D
var _wall_faces: PackedVector3Array
var _wall_buckets: Dictionary = {}
var support_stations: Array[Dictionary] = []
var expected_support_stations := 0

# R3 candidate controls: framing, tread edges, service spine, terminal landing.
const FRAME_SPACING := 5.0
const STRINGER_DEPTH := 0.42
const TRAY_OFFSET := 2.34

func build(abyss: ShoreAbyss) -> void:
	name = "DescentRoute"
	_stone = ShaderMaterial.new()
	_stone.shader = load("res://shaders/environment/abyss_ground.gdshader")
	_stone.set_shader_parameter("industrial",1.0)
	_iron = StandardMaterial3D.new()
	_iron.albedo_color = Color("594336")
	_iron.roughness = 0.58
	_iron.metallic = 0.35
	_treads = StandardMaterial3D.new()
	_treads.albedo_texture = load("res://assets/textures/environment/stairs/metal_grate_rusty_diff_1k.jpg")
	_treads.normal_enabled = true
	_treads.normal_texture = load("res://assets/textures/environment/stairs/metal_grate_rusty_nor_gl_1k.jpg")
	_treads.normal_scale = 0.55
	_treads.uv1_triplanar = true
	_treads.uv1_scale = Vector3.ONE*1.4
	_treads.cull_mode = BaseMaterial3D.CULL_DISABLED
	_treads.roughness = 0.82
	_treads.metallic = 0.35
	var deck := SurfaceTool.new()
	deck.begin(Mesh.PRIMITIVE_TRIANGLES)
	var support := SurfaceTool.new()
	support.begin(Mesh.PRIMITIVE_TRIANGLES)
	support.set_smooth_group(-1)
	# Keep each slab's hidden end faces out of its top-surface normals. Averaging
	# them produced huge alternating shaded bands when looking down the gallery.
	deck.set_smooth_group(-1)
	var metal := SurfaceTool.new()
	metal.begin(Mesh.PRIMITIVE_TRIANGLES)
	metal.set_smooth_group(-1)
	_build_lining(abyss)
	_wall_faces = (abyss.get_node("ExcavatedFacing") as MeshInstance3D).mesh.get_faces()
	_wall_faces.append_array((get_node("ConcreteCollars") as MeshInstance3D).mesh.get_faces())
	_wall_buckets.clear()
	for k in range(0, _wall_faces.size(), 3):
		var a := _wall_faces[k]; var b := _wall_faces[k+1]; var c := _wall_faces[k+2]
		var lo := int(floor(minf(a.y, minf(b.y, c.y)) / 5.0))
		var hi := int(floor(maxf(a.y, maxf(b.y, c.y)) / 5.0))
		for bucket in range(lo, hi + 1):
			if not _wall_buckets.has(bucket): _wall_buckets[bucket] = []
			(_wall_buckets[bucket] as Array).append(k)
	route_points.append(Vector3(float(abyss._road_curve.call(140.0)),0.025,140.0))
	for i in 641:
		route_points.append(abyss.route_point(float(i)/640.0))
	var post_distance := 2.0
	var brace_distance := FRAME_SPACING
	var lamp_distance := 18.0
	for i in route_points.size()-1:
		var a := route_points[i]
		var b := route_points[i+1]
		var side := Vector3(-(b-a).z,0,(b-a).x).normalized()
		var before := route_points[maxi(0,i-1)]
		var after := route_points[mini(route_points.size()-1,i+2)]
		var side_a := Vector3(-(b-before).z,0,(b-before).x).normalized()
		var side_b := Vector3(-(after-a).z,0,(after-a).x).normalized()
		# A welded strip has no internal end walls for the capsule to hit.
		_quad(support,a-side_a*2.2,a+side_a*2.2,b-side_b*2.2,b+side_b*2.2)
		# Horizontal treads and vertical risers, backed by a continuous collision
		# ramp so the capsule cannot snag on a riser or drop through step seams.
		var tread_end := Vector3(b.x,a.y,b.z)
		# Miter both ends at the shared turn bisectors; treads now meet at corners.
		var tread_p := a-side_a*2.2
		var tread_q := a+side_a*2.2
		var tread_r := tread_end-side_b*2.2
		var tread_s := tread_end+side_b*2.2
		var down := Vector3.DOWN*(maxf(0.0,a.y-b.y)+0.18)
		_quad(deck,tread_p,tread_q,tread_r,tread_s)
		_quad(deck,tread_r,tread_s,tread_r+down,tread_s+down)
		_quad(deck,tread_p+down,tread_q+down,tread_p,tread_q)
		_quad(deck,tread_p,tread_r,tread_p+down,tread_r+down)
		_quad(deck,tread_q+down,tread_s+down,tread_q,tread_s)
		# Steel nosings reveal each shallow tread from walking height. Intermediate
		# stringer carries the wide grating; no individual riser collision is added.
		if a.y-b.y>0.01:
			_beam(metal,tread_r-Vector3.UP*0.035,tread_s-Vector3.UP*0.035,0.07,0.07)
		_beam(metal,a-Vector3.UP*0.26,b-Vector3.UP*0.26,0.10,STRINGER_DEPTH)
		# Continuous guard support along the exposed inner edge.
		var guard := ShoreGeometry.add_box_collider(self,"GalleryGuard",(a+b)*0.5-side*2.17+Vector3.UP*0.43,Vector3(0.16,0.86,a.distance_to(b)+0.12))
		guard.rotation.y=atan2((b-a).x,(b-a).z)
		var inner_guard := ShoreGeometry.add_box_collider(self,"InnerGalleryGuard",(a+b)*0.5+side*2.17+Vector3.UP*0.43,Vector3(0.16,0.86,a.distance_to(b)+0.12))
		inner_guard.rotation.y=guard.rotation.y
		# At the tight entrance turn, straight offset boxes overshoot the welded
		# rail miters and intrude into the intended edge lane. Match those joints.
		if i<2:
			for pair in [[guard,-1.0],[inner_guard,1.0]]:
				var p: Vector3=a+side_a*2.17*pair[1]
				var q: Vector3=b+side_b*2.17*pair[1]
				pair[0].position=(p+q)*0.5+Vector3.UP*0.43
				pair[0].rotation.y=atan2((q-p).x,(q-p).z)
				pair[0].get_child(0).shape.size=Vector3(0.16,0.86,p.distance_to(q)+0.12)
		var length := a.distance_to(b)
		post_distance += length
		brace_distance += length
		lamp_distance += length
		for edge in [-1.0,1.0]:
			var p: Vector3 = a+side_a*2.1*float(edge)
			var q: Vector3 = b+side_b*2.1*float(edge)
			# Two continuous rails meet the same posts and supporting stringers.
			for height in [0.52,1.04]:
				_tube(metal,p+Vector3.UP*height,q+Vector3.UP*height,0.045)
			_beam(metal,p+Vector3.DOWN*0.23,q+Vector3.DOWN*0.23,0.12,STRINGER_DEPTH)
			_beam(metal,p+Vector3.UP*0.075,q+Vector3.UP*0.075,0.04,0.15)
			if post_distance >= 1.8:
				_tube(metal,p+Vector3.DOWN*0.22,p+Vector3.UP*1.04,0.055)
				_beam(metal,p-side_a*0.10,p+side_a*0.10,0.22,0.04)
		if post_distance >= 1.8: post_distance = 0.0
		# Force frames at the start/end of each rest platform, independently of
		# distance spacing. The same stations carry both sides of the gallery.
		var landing_joint := i>16 and ((i-1)%40==35 or (i-1)%40==0)
		if brace_distance >= FRAME_SPACING or landing_joint:
			brace_distance = 0.0
			_frame(metal,a,side_a,2.2)
		if lamp_distance >= 18.0:
			lamp_distance = 0.0
			_fixture(metal,a,side_a,i)
	var end := route_points[-1]
	var tangent := (route_points[-1]-route_points[-2]).normalized()
	var side := Vector3(-tangent.z,0,tangent.x).normalized()
	_solid_deck(deck,end,end+tangent*7.0,side,3.4)
	_solid_deck(support,end,end+tangent*7.0,side,3.4)
	_tube(metal,end+tangent*6.8-side*3.3+Vector3.UP,end+tangent*6.8+side*3.3+Vector3.UP,0.065)
	var end_guard := ShoreGeometry.add_box_collider(self,"LandingEndGuard",end+tangent*6.8+Vector3.UP*0.45,Vector3(6.8,0.9,0.13))
	end_guard.rotation.y=atan2(tangent.x,tangent.z)
	_terminal(metal,end,tangent,side)
	_cables(metal)
	deck.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ContinuousGallery",deck.commit(),_treads,false)
	support.generate_normals()
	var collision_deck := ShoreGeometry.add_static_mesh(self,"GallerySupport",support.commit(),_stone,true)
	collision_deck.visible=false
	metal.generate_normals()
	ShoreGeometry.add_static_mesh(self,"RailsGratingsAndCables",metal.commit(),_iron,false)
	_wall_faces.clear()
	_wall_buckets.clear()
	var basin := preload("res://src/world/chasm_basin.gd").new()
	add_child(basin)
	basin.build(abyss,end,tangent,side)

func _solid_deck(st: SurfaceTool,a: Vector3,b: Vector3,side: Vector3,width: float) -> void:
	var p := a-side*width
	var q := a+side*width
	var r := b-side*width
	var s := b+side*width
	var down := Vector3.DOWN*0.18
	_quad(st,p,q,r,s)
	_quad(st,p+down,r+down,p,r)
	_quad(st,q,s,q+down,s+down)
	_quad(st,p+down,q+down,r+down,s+down)
	_quad(st,p,q,p+down,q+down)
	_quad(st,r,r+down,s,s+down)

func _build_lining(abyss: ShoreAbyss) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Three substantial continuous collars follow the excavated wall.
	for depth_value in [4.0,46.0,94.0]:
		for i in 96:
			var a := TAU*float(i)/96.0
			var b := TAU*float(i+1)/96.0
			var depth := float(depth_value)
			var p := abyss.excavated_point(a,depth)
			var q := abyss.excavated_point(b,depth)
			var r := abyss.excavated_point(a,depth+5.5)
			var s := abyss.excavated_point(b,depth+5.5)
			var n0 := Vector3(-sin(a),0,cos(a))*0.6
			var n1 := Vector3(-sin(b),0,cos(b))*0.6
			var front_p := abyss.wall_point(a,depth)+n0
			var front_q := abyss.wall_point(b,depth)+n1
			var front_r := abyss.wall_point(a,depth+5.5)+n0
			var front_s := abyss.wall_point(b,depth+5.5)+n1
			_quad(st,front_p,front_q,front_r,front_s)
			_quad(st,p,q,front_p,front_q)
			_quad(st,front_r,front_s,r,s)
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ConcreteCollars",st.commit(),_stone,true)

func _cables(st: SurfaceTool) -> void:
	# One inspectable service spine outside the wall-side guard. Two armored
	# feeders sit in a steel ladder tray; short drops feed the existing lamps.
	var distance := 1.0
	for i in route_points.size()-1:
		var a := route_points[i]; var b := route_points[i+1]
		var sa := _route_side(i); var sb := _route_side(i+1)
		for edge in [-0.18,0.18]:
			_beam(st,a-sa*(TRAY_OFFSET+edge)+Vector3.UP*0.26,b-sb*(TRAY_OFFSET+edge)+Vector3.UP*0.26,0.035,0.13)
		for offset in [-0.08,0.08]:
			_tube(st,a-sa*(TRAY_OFFSET+offset)+Vector3.UP*0.29,b-sb*(TRAY_OFFSET+offset)+Vector3.UP*0.29,0.035)
		distance+=a.distance_to(b)
		if distance>=0.9:
			distance=0
			_beam(st,a-sa*2.08+Vector3.UP*0.235,a-sa*2.57+Vector3.UP*0.235,0.07,0.06)
			_beam(st,a-sa*2.1-Vector3.UP*0.23,a-sa*2.1+Vector3.UP*0.25,0.07,0.07)
			for offset in [-0.08,0.08]:
				var clamp_at: Vector3=a-sa*(TRAY_OFFSET+offset)+Vector3.UP*0.29
				_tube(st,clamp_at-sa*0.045-Vector3.UP*0.025,clamp_at-sa*0.045+Vector3.UP*0.045,0.012)
				_tube(st,clamp_at-sa*0.045+Vector3.UP*0.045,clamp_at+sa*0.045+Vector3.UP*0.045,0.012)
				_tube(st,clamp_at+sa*0.045+Vector3.UP*0.045,clamp_at+sa*0.045-Vector3.UP*0.025,0.012)
	var start := route_points[0]; var side := _route_side(0)
	var feed := start-side*TRAY_OFFSET
	_beam(st,feed-side*0.21+Vector3.UP*1.0,feed+side*0.21+Vector3.UP*1.0,0.65,1.30)
	_beam(st,feed-Vector3.UP*0.4,feed+Vector3.UP*0.40,0.22,0.22)
	# Feeder enters buried supply conduit at the road; cabinet has a framed door.
	_beam(st,feed+side*0.21+Vector3.UP*1.0,feed+side*0.245+Vector3.UP*1.0,0.53,1.14)
	_tube(st,feed-Vector3.UP*1.0,feed+Vector3.UP*0.40,0.065)

func _route_side(i: int) -> Vector3:
	var d := route_points[mini(i+1,route_points.size()-1)]-route_points[maxi(0,i-1)]
	return Vector3(-d.z,0,d.x).normalized()

func _wall_attachment(origin: Vector3,outward: Vector3) -> Dictionary:
	var nearest := INF
	var result := {}
	# Intersect the actual visible triangles, including concrete collars and
	# authored recesses. Sampling the smooth shaft formula leaves floating plates.
	var bucket := int(floor(origin.y / 5.0))
	for k in _wall_buckets.get(bucket, []):
		var a := _wall_faces[k]; var b := _wall_faces[k+1]; var c := _wall_faces[k+2]
		if origin.y<minf(a.y,minf(b.y,c.y)) or origin.y>maxf(a.y,maxf(b.y,c.y)): continue
		var hit = Geometry3D.ray_intersects_triangle(origin,outward,a,b,c)
		if hit==null: continue
		var distance: float=origin.distance_to(hit)
		if distance>=nearest: continue
		nearest=distance
		var normal := (b-a).cross(c-a).normalized()
		if normal.dot(outward)>0: normal=-normal
		result={"point":hit,"normal":normal}
	return result

func _frame(st: SurfaceTool,at: Vector3,inward: Vector3,half_width: float) -> void:
	var forward := Vector3(inward.z,0,-inward.x)
	var cross := at-Vector3.UP*0.48
	_beam(st,cross-inward*half_width,cross+inward*half_width,0.24,0.34)
	if at.y>-0.1 and at.z<142.5:
		# Road-side threshold bears directly in the unexcavated headland.
		for edge in [-half_width,0.0,half_width]:
			var foot: Vector3 = cross+inward*edge
			_beam(st,foot-Vector3.UP*1.2,foot+Vector3.UP*0.25,0.38,0.38)
		return
	expected_support_stations+=2
	# Twin bracket planes resist twist; each reaches the exposed stringer.
	for offset in [-0.48,0.48]:
		var seat: Vector3 = cross+forward*offset
		var upper := _wall_attachment(seat,-inward)
		var lower := _wall_attachment(seat-Vector3.UP*3.0,-inward)
		# R2's recessed break-off facing has open panel side edges. Move an
		# anchor sideways onto intact facing when the first ray crosses a seam;
		# do not invent a smooth wall or place a floating plate in the opening.
		if upper.is_empty(): upper=_wall_attachment(seat+forward,-inward)
		if lower.is_empty(): lower=_wall_attachment(seat+forward-Vector3.UP*3.0,-inward)
		assert(not upper.is_empty() and not lower.is_empty(),"Gallery frame has no real rock bearing at "+str(at)+" upper="+str(upper)+" lower="+str(lower))
		if upper.is_empty() or lower.is_empty(): continue
		var high: Vector3=upper.point+upper.normal*0.12
		var low: Vector3=lower.point+lower.normal*0.12
		for contact in [upper,lower]:
			var p: Vector3=contact.point; var n: Vector3=contact.normal
			# A short bedded shoe reaches behind uneven stone, face plate follows
			# the struck triangle normal, bolt heads stay on the visible side.
			_beam(st,p-n*0.32,p+n*0.12,0.68,0.76)
			var across := n.cross(Vector3.UP).normalized()
			var up := across.cross(n).normalized()
			for x in [-0.23,0.23]:
				for y in [-0.26,0.26]:
					var bolt: Vector3=p+across*x+up*y
					_tube(st,bolt+n*0.1,bolt+n*0.20,0.045)
		_beam(st,high,seat+inward*half_width,0.22,0.34)
		_beam(st,low,seat+inward*(half_width-0.12),0.22,0.26)
		_beam(st,low,high,0.20,0.24)
		support_stations.append({"deck":at,"upper":upper.point,"lower":lower.point,"outer_seat":seat+inward*half_width})
	# Bearing ties join the paired cantilevers beneath all three stringers.
	for edge in [-half_width,0.0,half_width]:
		_beam(st,cross+inward*edge-forward*0.65,cross+inward*edge+forward*0.65,0.22,0.34)

func _fixture(st: SurfaceTool,at: Vector3,side: Vector3,index: int) -> void:
	var post := at-side*2.1
	_beam(st,post-Vector3.UP*0.35,post+Vector3.UP*1.7,0.085,0.085)
	var lamp := post+side*0.20+Vector3.UP*1.35
	_beam(st,post+Vector3.UP*1.55,lamp+Vector3.UP*0.21,0.08,0.08)
	_beam(st,lamp+Vector3.UP*0.21-side*0.13,lamp+Vector3.UP*0.21+side*0.13,0.22,0.07)
	_tube(st,at-side*TRAY_OFFSET+Vector3.UP*0.29,post+Vector3.UP*0.29,0.03)
	_tube(st,post+Vector3.UP*0.29,post+Vector3.UP*1.35,0.03)
	_tube(st,post+Vector3.UP*1.35,lamp,0.03)
	_lamp(lamp,index)

func _terminal(st: SurfaceTool,end: Vector3,tangent: Vector3,side: Vector3) -> void:
	# Preserve the R2 slab and stair mouth exactly. Frame the widened platform,
	# guarding its perimeter but leaving the full 3.2 m stair opening clear.
	for along in [0.6,3.8,6.6]: _frame(st,end+tangent*along,side,3.4)
	for edge in [-3.3,0.0,3.3]:
		_beam(st,end+side*edge-Vector3.UP*0.23,end+tangent*7+side*edge-Vector3.UP*0.23,0.14,STRINGER_DEPTH)
	var corners := [
		[end-side*2.1,end-side*3.3],
		[end-side*3.3,end+tangent*6.8-side*3.3],
		[end+tangent*6.8-side*3.3,end+tangent*6.8+side*3.3],
		[end+side*2.1,end+side*3.3],
		[end+side*3.3,end+tangent*2.2+side*3.3],
		[end+tangent*5.4+side*3.3,end+tangent*6.8+side*3.3]]
	for pair in corners:
		var a: Vector3=pair[0]; var b: Vector3=pair[1]
		for height in [0.52,1.04]: _tube(st,a+Vector3.UP*height,b+Vector3.UP*height,0.045)
		_beam(st,a+Vector3.UP*0.075,b+Vector3.UP*0.075,0.04,0.15)
		var count := ceili(a.distance_to(b)/1.7)
		for i in count+1:
			var p := a.lerp(b,float(i)/count)
			_tube(st,p-Vector3.UP*0.23,p+Vector3.UP*1.04,0.055)
		var guard := ShoreGeometry.add_box_collider(self,"TerminalGuard",(a+b)*0.5+Vector3.UP*0.43,Vector3(0.16,0.86,a.distance_to(b)))
		guard.rotation.y=atan2((b-a).x,(b-a).z)
	var source := end-side*TRAY_OFFSET+Vector3.UP*0.29
	# Across the underside, then up at the stair's existing armored-cable end.
	var under_a := end+tangent*5.5-side*TRAY_OFFSET-Vector3.UP*0.35
	var under_b := end+tangent*5.5+side*3.4-Vector3.UP*0.35
	var destination := end+tangent*5.5+side*3.4+Vector3.UP*0.12
	for pair in [[source,under_a],[under_a,under_b],[under_b,destination]]:
		_tube(st,pair[0],pair[1],0.04)
	for i in 7:
		var p := under_a.lerp(under_b,float(i)/6)
		_beam(st,p-Vector3.UP*0.05,p+Vector3.UP*0.15,0.10,0.10)

func _beam(st: SurfaceTool,a: Vector3,b: Vector3,width: float,height: float) -> void:
	var forward := (b-a).normalized()
	var side := forward.cross(Vector3.UP).normalized()
	if side.length_squared()<0.1: side=Vector3.RIGHT
	var up := side.cross(forward).normalized()
	var x := side*width*0.5; var y := up*height*0.5
	_quad(st,a-x+y,a+x+y,b-x+y,b+x+y)
	_quad(st,a+x-y,a-x-y,b+x-y,b-x-y)
	_quad(st,a-x-y,a-x+y,b-x-y,b-x+y)
	_quad(st,a+x+y,a+x-y,b+x+y,b+x-y)
	_quad(st,a-x-y,a+x-y,a-x+y,a+x+y)
	_quad(st,b+x-y,b-x-y,b+x+y,b-x+y)

func _lamp(at: Vector3,index: int) -> void:
	var bulb := MeshInstance3D.new()
	bulb.name = "GalleryLamp_%d" % index
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.13,0.34,0.13)
	bulb.mesh = mesh
	bulb.position = at
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color("b4a97d") if index%44 == 0 else Color("668a91")
	bulb.material_override = mat
	add_child(bulb)
	var light := OmniLight3D.new()
	light.light_color = mat.albedo_color
	light.light_energy = 2.4
	light.omni_range = 11
	light.omni_attenuation = 1.2
	light.position = at+Vector3.UP*0.25
	add_child(light)

func _tube(st: SurfaceTool,a: Vector3,b: Vector3,radius: float) -> void:
	var direction := (b-a).normalized()
	var across := direction.cross(Vector3.UP).normalized()
	if across.length_squared()<0.1: across = Vector3.RIGHT
	var side := direction.cross(across).normalized()
	for i in 5:
		var t0 := TAU*float(i)/5.0
		var t1 := TAU*float(i+1)/5.0
		var u := (across*cos(t0)+side*sin(t0))*radius
		var v := (across*cos(t1)+side*sin(t1))*radius
		_quad(st,a+u,a+v,b+u,b+v)

func _quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	ShoreGeometry.add_triangle(st,a,b,c)
	ShoreGeometry.add_triangle(st,b,d,c)
