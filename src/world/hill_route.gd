class_name ShoreHillRoute
extends Node3D
## Complete ascent using the previewed switchback, with authored approach and upper flights.
var route: PackedVector3Array=[]
var bearings: Array=[]
var _wood:=SurfaceTool.new()
var _ground: ShoreGroundSurface
var _rail:=SurfaceTool.new()
var _footing:=SurfaceTool.new()
var shelf: Vector3
var _serial:=0
var _section_refinement:=false
var _deck_connections: Array=[]
var _landing_records: Array=[]
var _guard_records: Array=[]

func build(terrain: ShoreTerrain, road: Callable) -> void:
	name="HillMaintenanceSteps"
	_ground=terrain.ground
	_wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	_rail.begin(Mesh.PRIMITIVE_TRIANGLES)
	_footing.begin(Mesh.PRIMITIVE_TRIANGLES)
	shelf=Vector3(float(road.call(94.0))+17.0,0,98)
	# A real two-lane reversal needs more than the old 3 m square landing.
	# Keep 2.7 m flights; this 6.8 x 4 m local terrace provides the turning room.
	shelf.y=_pad_height(shelf,Vector2(6.8,4.0))+0.35
	var a:=Vector3(float(road.call(84.0))+10.5,0,84)
	a.y=_pad_height(a,Vector2(3,3))+0.35
	var c:=Vector3(float(road.call(84.0))+20.5,0,84)
	c.y=_pad_height(c,Vector2(3,3))+0.35
	var incoming:=shelf+Vector3(-1.7,0,-2.0)
	var outgoing:=shelf+Vector3(1.7,0,-2.0)
	route=PackedVector3Array([a,incoming,shelf+Vector3(-1.7,0,0),shelf+Vector3(1.7,0,0),outgoing,c])
	_section_refinement=true
	_flight(a,incoming,1.55,0.0)
	_flight(outgoing,c,0.0,2.2)
	_landing(shelf,Vector2(6.8,4.0),false)
	_landing(a,Vector2(3,3),false)
	# The representative construction was rendered and walked before extending
	# its framing to the connected ascent. Endpoints and fitted heights stay fixed.
	# Preserve the platform footprint and two-flight direction, then connect both ends.
	var approach: PackedVector3Array=[]
	for v in [Vector2(4.8,62),Vector2(5.5,73),Vector2(5.5,84)]:
		var point:=Vector3(float(road.call(v.y))+v.x,0,v.y)
		point.y=_pad_height(point,Vector2(3,3))+0.35
		approach.append(point)
	approach.append(a)
	_fit_connections(approach,false,true)
	for j in approach.size()-1:
		_flight(approach[j],approach[j+1],1.55,2.2)
		_landing(approach[j],Vector2(3,3),false)
	var entry:=Vector3(float(road.call(62)),0.03,62)
	var edge:=approach[0]-Vector3(1.5,0,0)
	_deck_span(entry,edge,Vector3(0,0,1))
	var upper:=_upper_ascent(c,road)
	var complete: PackedVector3Array=[entry]
	for j in approach.size()-1:complete.append(approach[j])
	complete.append_array(route)
	complete.append_array(upper)
	route=complete
	var lamp:=OmniLight3D.new();lamp.position=approach[0]+Vector3.UP*1.4
	lamp.light_color=Color("c3a06e");lamp.light_energy=1.4;lamp.omni_range=9.0
	add_child(lamp)
	# Terrace perimeter guards, with two open flight portals on the south edge.
	var nw:=shelf+Vector3(-3.4,0,2);var ne:=shelf+Vector3(3.4,0,2)
	var sw:=shelf+Vector3(-3.4,0,-2);var se:=shelf+Vector3(3.4,0,-2)
	_guard(sw,nw);_guard(nw,ne);_guard(ne,se)
	_guard(sw,sw+Vector3(0.35,0,0));_guard(se-Vector3(0.35,0,0),se)
	_guard(shelf+Vector3(-0.35,0,-2),shelf+Vector3(0.35,0,-2))
	_complete_flat_guards()
	_complete_landing_guards()
	# Open board joints remain; site drainage detailing is still artistic debt.
	var iron:=StandardMaterial3D.new();iron.albedo_color=Color("32332d");iron.roughness=0.8
	var material:=ShaderMaterial.new();material.shader=load("res://shaders/environment/trail_timber.gdshader")
	material.set_shader_parameter("timber",load("res://assets/textures/environment/r4b/wood_planks_grey_diff_1k.jpg"))
	material.set_shader_parameter("roughness_map",load("res://assets/textures/environment/r4b/wood_planks_grey_rough_1k.jpg"))
	ShoreGeometry.add_static_mesh(self,"TimberConstruction",_wood.commit(),material,false)
	_rail.generate_normals()
	ShoreGeometry.add_static_mesh(self,"Fasteners",_rail.commit(),iron,false)
	_footing.generate_normals()
	var support:=ShoreGeometry.add_static_mesh(self,"SmoothFooting",_footing.commit(),material,true)
	support.visible=false;support.get_child(0).set_meta("footstep_surface","wood")
	print("R5A_PLAYABLE_SWITCHBACK route=",route," shelf=",shelf," bearings=",bearings.size())

func _pad_height(at: Vector3, size: Vector2) -> float:
	var high:=-INF
	for x in 9:
		for z in 9:
			high=maxf(high,_ground.height(at.x+(x/8.0-0.5)*size.x,at.z+(z/8.0-0.5)*size.y))
	return high

func _flight(a: Vector3,b: Vector3,start_flat: float,end_flat: float) -> void:
	var flat:=Vector3(b.x-a.x,0,b.z-a.z)
	var length:=flat.length();var direction:=flat.normalized();var side:=direction.cross(Vector3.UP)
	var start:=a+direction*start_flat
	var finish:=b-direction*end_flat
	if start_flat>0.01:_deck_span(a,start,side)
	if end_flat>0.01:_deck_span(finish,b,side)
	length=Vector2(finish.x-start.x,finish.z-start.z).length()
	if absf(b.y-a.y)/maxf(length,0.01)<0.12:
		# Gentle grades are continuous boardwalks, not centimetre-high fake stairs.
		_deck_span(start,finish,side)
		return
	var steps:=maxi(ceili(length/0.38),ceili(absf(b.y-a.y)/0.19))
	var yaw:=atan2(direction.x,direction.z)
	for i in steps:
		var t:=(i+0.5)/steps
		var at:=start.lerp(finish,t)
		var top:=lerpf(a.y,b.y,(i+1.0)/steps)
		_box(Vector3(2.7,0.16,length/steps+0.018),Transform3D(Basis(Vector3.UP,yaw),Vector3(at.x,top-0.08,at.z)),0,0.65 if i!=steps/2 else 0.95)
	# Continuous support, matching the stair envelope within one small riser.
	_deck_span(start,finish,side,false)

func _deck_span(a: Vector3,b: Vector3,side: Vector3,flat: bool=true) -> void:
	_deck_connections.append({"a":a,"b":b,"side":side,"flat":flat})
	ShoreGeometry.add_triangle(_footing,a-side*1.35,a+side*1.35,b-side*1.35)
	ShoreGeometry.add_triangle(_footing,a+side*1.35,b+side*1.35,b-side*1.35)
	if flat:
		var count:=maxi(1,ceili(a.distance_to(b)/0.25))
		for i in count:
			_box(Vector3(2.7,0.16,a.distance_to(b)/count-0.01),Transform3D(Basis.looking_at((b-a).normalized()),a.lerp(b,(i+0.5)/count)-Vector3.UP*0.08),0,0.72)
	for sign_side in [-1.0,1.0]:
		var start: Vector3=a+side*1.24*sign_side;var finish: Vector3=b+side*1.24*sign_side
		_member(start-Vector3.UP*0.31,finish-Vector3.UP*0.31,0.22,0.46)
		if not flat:_guard(start,finish)
		var count:=maxi(1,ceili(a.distance_to(b)/3.2))
		for k in count+1:
			var at:=start.lerp(finish,k/float(count))
			_bearing(at)
			if _section_refinement and k<count and k%2==0:
				_braced_bay(at,start.lerp(finish,(k+1.0)/count))
	if _section_refinement:
		var count:=maxi(1,ceili(a.distance_to(b)/3.2))
		for k in count+1:
			var at:=a.lerp(b,k/float(count))
			_member(at-side*1.42-Vector3.UP*0.35,at+side*1.42-Vector3.UP*0.35,0.24,0.28)
			_braced_bay(at-side*1.24,at+side*1.24)

func _landing(at: Vector3,size: Vector2,terrace: bool) -> void:
	_landing_records.append({"at":at,"size":size})
	var board_count:=ceili(size.y/0.24)
	for i in board_count:
		var z:=at.z-size.y/2+(i+0.5)*size.y/board_count
		# Two replaceable boards across the large shelf, with a supported central splice.
		var pieces:=2 if size.x>4.0 else 1
		for j in pieces:
			var center:=Vector3(at.x-size.x/2+(j+0.5)*size.x/pieces,at.y-0.1,z)
			_box(Vector3(size.x/pieces-0.012,0.20,size.y/board_count-0.012),Transform3D(Basis.IDENTITY,center),0,0.72)
	var nw:=at+Vector3(-size.x/2,0,-size.y/2)
	var ne:=at+Vector3(size.x/2,0,-size.y/2)
	var sw:=at+Vector3(-size.x/2,0,size.y/2)
	var se:=at+Vector3(size.x/2,0,size.y/2)
	ShoreGeometry.add_triangle(_footing,nw,sw,ne)
	ShoreGeometry.add_triangle(_footing,ne,sw,se)
	for x in [-size.x*0.43,0.0,size.x*0.43]:
		_member(at+Vector3(x,-0.32,-size.y/2),at+Vector3(x,-0.32,size.y/2),0.2,0.3)
		for z in [-size.y*0.43,size.y*0.43]: _bearing(at+Vector3(x,0,z))
	if _section_refinement:
		for z in [-size.y*0.43,size.y*0.43]:
			_member(at+Vector3(-size.x/2,-0.53,z),at+Vector3(size.x/2,-0.53,z),0.26,0.30)
			for x in [-size.x*0.43,0.0]:
				_braced_bay(at+Vector3(x,0,z),at+Vector3(x+size.x*0.43,0,z))
		for x in [-size.x*0.43,size.x*0.43]:
			_braced_bay(at+Vector3(x,0,-size.y*0.43),at+Vector3(x,0,size.y*0.43))
	if terrace:
		var fill:=SurfaceTool.new();fill.begin(Mesh.PRIMITIVE_TRIANGLES)
		var corners=[Vector3(-size.x/2+0.14,0,-size.y/2+0.14),Vector3(size.x/2-0.14,0,-size.y/2+0.14),Vector3(size.x/2-0.14,0,size.y/2-0.14),Vector3(-size.x/2+0.14,0,size.y/2-0.14)]
		for i in 4:
			var p: Vector3=at+corners[i]-Vector3.UP*0.43
			var q: Vector3=at+corners[(i+1)%4]-Vector3.UP*0.43
			var lowp:=Vector3(p.x,_ground.height(p.x,p.z)-0.12,p.z)
			var lowq:=Vector3(q.x,_ground.height(q.x,q.z)-0.12,q.z)
			ShoreGeometry.add_triangle(fill,p,lowp,q);ShoreGeometry.add_triangle(fill,q,lowp,lowq)
			ShoreGeometry.add_triangle(fill,at-Vector3.UP*0.43,p,q)
			# Retaining crib transfers the fill load to embedded vertical uprights.
			var courses:=maxi(1,ceili((p.y+q.y-lowp.y-lowq.y)*0.5/0.30))
			for course in courses:
				var h:=p.y-course*0.30
				_member(Vector3(p.x,h,p.z),Vector3(q.x,h,q.z),0.17,0.22)
		fill.generate_normals()
		var soil:=ShoreGeometry.make_ps1_material(Color("454237"),Color("282e26"),0.7,0,0.4)
		ShoreGeometry.add_static_mesh(self,"CompactedShelfFill",fill.commit(),soil,true)

func _support_foot(at: Vector3) -> Vector3:
	var foot:=Vector3(at.x,_ground.height(at.x,at.z),at.z)
	if at.y-foot.y<3.0:return foot
	# Surveyed steep uphill ground can carry short raking bents. Keep deck,
	# landings, terrain and every walking/guard collision exactly unchanged.
	var slope:=Vector3(_ground.height(at.x+.5,at.z)-_ground.height(at.x-.5,at.z),0,_ground.height(at.x,at.z+.5)-_ground.height(at.x,at.z-.5))
	if slope.length()<.3:return foot
	var uphill:=slope.normalized()
	for k in range(1,10):
		var p:=at+uphill*(k*.5)
		p.y=_ground.height(p.x,p.z)
		if p.y>at.y-1.1:break
		if p.y>foot.y:foot=p
		if at.y-foot.y<2.1:break
	return foot

func _bearing(at: Vector3) -> void:
	var foot:=_support_foot(at)
	var ground:=foot.y
	var top:=at-Vector3.UP*0.12
	var section:=0.30 if _section_refinement and top.y-ground>2.5 else 0.19
	var foundation:=ground
	for dx in [-section*0.5,section*0.5]:
		for dz in [-section*0.5,section*0.5]:foundation=minf(foundation,_ground.height(foot.x+dx,foot.z+dz))
	var low:=Vector3(foot.x,foundation-0.35,foot.z)
	_member(low,top,section,section)
	bearings.append({"x":foot.x,"z":foot.z,"top_x":at.x,"top_z":at.z,"ground":ground,"bottom":low.y,"top":top.y,"section":section})
	# Small stone bearing pad is half buried, tied to the actual sampled ground.
	var stone:=BoxMesh.new();stone.size=Vector3(0.48,0.30,0.48)
	_rail.append_from(stone,0,Transform3D(Basis.IDENTITY,Vector3(foot.x,foundation-0.05,foot.z)))

func _braced_bay(a: Vector3,b: Vector3) -> void:
	# Short knee braces connect the actual inclined bent to its beam. No
	# repeated storey-high lattice. The raking leg transfers load into uphill soil.
	var foot:=_support_foot(a)
	var top:=a-Vector3.UP*.40
	if top.y-foot.y<.8:return
	var knee:=top.lerp(foot,minf(.55,1.25/top.distance_to(foot)))
	var beam:=a.lerp(b,minf(.55,1.4/maxf(a.distance_to(b),.01)))-Vector3.UP*.40
	_member(knee,beam,.16,.20)

func _guard(a: Vector3,b: Vector3) -> void:
	if a.distance_to(b)<0.05:return
	_guard_records.append({"a":a,"b":b})
	for h in [0.48,1.04]: _member(a+Vector3.UP*h,b+Vector3.UP*h,0.11,0.13)
	var count:=maxi(1,ceili(a.distance_to(b)/1.8))
	for k in count+1:
		var at:=a.lerp(b,k/float(count))
		_member(at-Vector3.UP*0.2,at+Vector3.UP*1.10,0.14,0.14)
		var bolt:=BoxMesh.new();bolt.size=Vector3(0.18,0.06,0.035)
		_rail.append_from(bolt,0,Transform3D(Basis.IDENTITY,at+Vector3.UP*0.95))
	var shape:=BoxShape3D.new();shape.size=Vector3(0.13,1.1,a.distance_to(b))
	var collider:=CollisionShape3D.new();collider.shape=shape
	var body:=StaticBody3D.new();body.name="Guard"
	body.transform=Transform3D(Basis.looking_at((b-a).normalized()),(a+b)/2+Vector3.UP*0.55)
	body.add_child(collider);add_child(body)

func _complete_flat_guards() -> void:
	for span in _deck_connections:
		if not span.flat:continue
		# The road-mouth connector starts inside the carriageway. Side rails
		# here would cut across the normal road approach before the trail begins.
		if span.a.is_equal_approx(route[0]):continue
		for sign_side in [-1.0,1.0]:
			var a: Vector3=span.a+span.side*1.24*sign_side
			var b: Vector3=span.b+span.side*1.24*sign_side
			var count:=maxi(1,ceili(a.distance_to(b)/0.08));var begin:=-1
			for k in count+1:
				var needs:=k<count;var p:=a.lerp(b,(k+0.5)/count)
				for landing in _landing_records:
					var d: Vector3=p-landing.at
					if absf(d.y)<0.3 and absf(d.x)<landing.size.x*0.5+0.1 and absf(d.z)<landing.size.y*0.5+0.1:needs=false;break
				if needs and begin<0:begin=k
				if not needs and begin>=0:
					_guard(a.lerp(b,begin/float(count)),a.lerp(b,k/float(count)));begin=-1

func _complete_landing_guards() -> void:
	# Clip perimeter protection around actual walkway portals, including flat
	# connectors. Existing guards remain authoritative. No walking portal closes.
	for landing in _landing_records:
		var at: Vector3=landing.at;var half: Vector2=landing.size*0.5
		var corners: Array[Vector3]=[at+Vector3(-half.x,0,-half.y),at+Vector3(half.x,0,-half.y),at+Vector3(half.x,0,half.y),at+Vector3(-half.x,0,half.y)]
		for edge in 4:
			var a:=corners[edge];var b:=corners[(edge+1)%4]
			var count:=ceili(a.distance_to(b)/0.08)
			var begin:=-1
			for k in count+1:
				var needs:=k<count
				var p:=a.lerp(b,(k+0.5)/count)
				if needs:
					for span in _deck_connections:
						var closest:=Geometry3D.get_closest_point_to_segment(p,span.a,span.b)
						if absf(closest.y-p.y)<0.25 and Vector2(closest.x-p.x,closest.z-p.z).length()<1.42:needs=false;break
					for guard in _guard_records:
						if Geometry3D.get_closest_point_to_segment(p,guard.a,guard.b).distance_to(p)<0.25:needs=false;break
				if needs and begin<0:begin=k
				if not needs and begin>=0:
					_guard(a.lerp(b,begin/float(count)),a.lerp(b,k/float(count)))
					begin=-1

func _member(a: Vector3,b: Vector3,width: float,depth: float) -> void:
	if a.distance_to(b)<0.005:return
	_box(Vector3(width,depth,a.distance_to(b)),Transform3D(Basis.looking_at((b-a).normalized(),Vector3.RIGHT if absf((b-a).normalized().y)>0.99 else Vector3.UP),(a+b)/2),2,0.68)

func _box(size: Vector3,pose: Transform3D,grain_axis: int,tint: float) -> void:
	var mesh:=BoxMesh.new();mesh.size=size
	var arrays:=mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	_serial+=1
	for i in indices:
		var v:=vertices[i];var n:=normals[i]
		var across:=(grain_axis+1)%3
		if absf(n[across])>0.5: across=(grain_axis+2)%3
		var end:=absf(n[grain_axis])>0.5
		var u:=0.03+(v[across]/maxf(size[across],0.01)+0.5)*0.15
		var length_uv: float=v[grain_axis]/2.14+(_serial%7)*0.137
		if end: length_uv=v[(grain_axis+2)%3]/2.14
		_wood.set_uv(Vector2(u,length_uv))
		_wood.set_color(Color(1.0 if end else 0.0,tint,0,1))
		_wood.set_normal((pose.basis*n).normalized())
		_wood.add_vertex(pose*v)

func _fit_connections(points: PackedVector3Array,lock_first: bool,lock_last: bool) -> void:
	# Sample the exact sloped footing, including both edges. Preserve prototype joins.
	for iteration in 16:
		for j in points.size()-1:
			var a:=points[j];var b:=points[j+1]
			var flat:=Vector3(b.x-a.x,0,b.z-a.z);var length:=flat.length()
			var side:=flat.normalized().cross(Vector3.UP)
			var deficit:=0.0
			for k in range(1,40):
				var t:=k/40.0;var u:=clampf((t*length-1.55)/(length-3.75),0,1)
				var at:=a.lerp(b,t);var deck:=lerpf(a.y,b.y,u)
				for lane in [-1.35,0.0,1.35]:
					var pos: Vector3=at+side*lane
					var need:=_ground.height(pos.x,pos.z)+0.18-deck
					if j==0 and lock_first:need/=maxf(u,0.1)
					if j==points.size()-2 and lock_last:need/=maxf(1.0-u,0.1)
					deficit=maxf(deficit,need)
			if not (j==0 and lock_first):points[j].y+=deficit
			if not (j==points.size()-2 and lock_last):points[j+1].y+=deficit
			var max_rise:=(length-3.75)*1.0 # 45 degrees, below capsule maximum.
			if points[j+1].y-points[j].y>max_rise and not (j==0 and lock_first):points[j].y=points[j+1].y-max_rise
			if points[j].y-points[j+1].y>max_rise and not (j==points.size()-2 and lock_last):points[j+1].y=points[j].y-max_rise

func _upper_ascent(c: Vector3,road: Callable) -> PackedVector3Array:
	var centers: PackedVector3Array=[c]
	for v in [Vector2(20.5,72),Vector2(27,94),Vector2(32,108),Vector2(38,98),Vector2(45,106),Vector2(51,99),Vector2(58,108)]:
		var at:=Vector3(float(road.call(v.y))+v.x,0,v.y)
		at.y=_pad_height(at,Vector2(3,3) if centers.size()==1 else Vector2(6.8,4))+0.35
		centers.append(at)
	var incoming: Array[Vector3]=[Vector3.ZERO,Vector3(0,0,1.5),Vector3(0,0,-2),Vector3(-1.7,0,-2),Vector3(-1.7,0,2),Vector3(-1.7,0,-2),Vector3(-1.7,0,2),Vector3(0,0,-2)]
	var outgoing: Array[Vector3]=[Vector3(0,0,-1.5),Vector3(1.5,0,0),Vector3(0,0,2),Vector3(1.7,0,-2),Vector3(1.7,0,2),Vector3(1.7,0,-2),Vector3(1.7,0,2),Vector3.ZERO]
	# Fit each flight's full width to the exact terrain. Locked first join retains
	# the photographed prototype, with shared terrace heights rather than overlaps.
	for iteration in 20:
		for j in centers.size()-1:
			var a:=centers[j]+outgoing[j];var b:=centers[j+1]+incoming[j+1]
			var flat:=Vector3(b.x-a.x,0,b.z-a.z);var side:=flat.normalized().cross(Vector3.UP)
			var deficit:=0.0
			for k in range(1,40):
				var t:=k/40.0;var at:=a.lerp(b,t)
				var start_flat:=0.0 if j==0 else 0.65
				var u:=clampf((t*flat.length()-start_flat)/(flat.length()-start_flat-0.65),0,1)
				at.y=lerpf(a.y,b.y,u)
				for lane in [-1.35,0.0,1.35]:
					var pos: Vector3=at+side*lane
					var need:=_ground.height(pos.x,pos.z)+0.20-at.y
					deficit=maxf(deficit,need/maxf(u,0.1) if j==0 else need)
			if j>0:centers[j].y+=deficit
			centers[j+1].y+=deficit
			if centers[j+1].y-centers[j].y>flat.length()-1.3 and j>0:centers[j].y=centers[j+1].y-flat.length()+1.3
			if centers[j].y-centers[j+1].y>flat.length()-1.3:centers[j+1].y=centers[j].y-flat.length()+1.3
	var result: PackedVector3Array=[]
	_landing(c,Vector2(3,3),false)
	result.append(c+outgoing[0])
	for j in centers.size()-1:
		var start:=centers[j]+outgoing[j];var finish:=centers[j+1]+incoming[j+1]
		_flight(start,finish,0.0 if j==0 else 0.65,0.65)
		var at:=centers[j+1]
		_landing(at,Vector2(3,3) if j==0 else Vector2(6.8,4),false)
		result.append(finish)
		result.append(at+Vector3(incoming[j+1].x,0,0))
		if j+1<centers.size()-1:
			result.append(at+Vector3(outgoing[j+1].x,0,0))
			result.append(at+outgoing[j+1])
		if j==0:continue
		# Outer terrace edges guard the drop; flight-side portals stay unobstructed.
		_guard(at+Vector3(-3.4,0,-2),at+Vector3(-3.4,0,2))
		_guard(at+Vector3(3.4,0,-2),at+Vector3(3.4,0,2))
		if incoming[j+1].z<0 and outgoing[j+1].z<=0:_guard(at+Vector3(-3.4,0,2),at+Vector3(3.4,0,2))
		if incoming[j+1].z>0 and outgoing[j+1].z>=0:_guard(at+Vector3(-3.4,0,-2),at+Vector3(3.4,0,-2))
	return result
