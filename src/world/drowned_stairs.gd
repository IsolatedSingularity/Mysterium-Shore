extends RefCounted
## Two supported maintenance flights. The last tread lands in sediment.
const HALF_WIDTH := 1.6

static func build(parent: Node3D,end: Vector3,tangent: Vector3,inward: Vector3,socket: Vector3) -> PackedVector3Array:
	var root := Node3D.new(); root.name="DrownedMaintenanceStairs"; parent.add_child(root)
	var iron := StandardMaterial3D.new()
	iron.albedo_color=Color("504b43"); iron.roughness=0.83; iron.metallic=0.45
	var tread := StandardMaterial3D.new()
	tread.albedo_texture=load("res://assets/textures/environment/stairs/metal_grate_rusty_diff_1k.jpg")
	tread.uv1_triplanar=true; tread.uv1_scale=Vector3.ONE*1.4
	tread.roughness=0.87; tread.metallic=0.35
	# Join at the actual 3.4 m landing edge. Starting inside the slab drops the
	# ramp under its vertical side and traps a returning capsule on that lip.
	var top := end+tangent*3.8+inward*3.4
	var finish := top+inward*24.0
	finish.y=ShoreBasinFloor.height(Vector2(finish.x,finish.z),Vector2(top.x,top.z),Vector2(socket.x,socket.z))+0.10
	var middle_a := top+inward*10.6; middle_a.y=lerpf(top.y,finish.y,0.5)
	var middle_b := middle_a+inward*2.8
	var points := PackedVector3Array([end,end+tangent*3.8,top,middle_a,middle_b,finish])
	var support := SurfaceTool.new(); support.begin(Mesh.PRIMITIVE_TRIANGLES)
	for flight in [[top,middle_a],[middle_b,finish]]:
		var a: Vector3=flight[0]; var b: Vector3=flight[1]
		_quad(support,a-tangent*HALF_WIDTH,a+tangent*HALF_WIDTH,b-tangent*HALF_WIDTH,b+tangent*HALF_WIDTH)
		for step in 24:
			var p := a.lerp(b,float(step)/24)
			var q := a.lerp(b,float(step+1)/24)
			var mesh := BoxMesh.new(); mesh.size=Vector3(HALF_WIDTH*2,0.12,Vector2(q.x-p.x,q.z-p.z).length()+0.025)
			var node := ShoreGeometry.add_static_mesh(root,"SiltedTread",mesh,tread,false)
			node.position=(p+q)*0.5; node.position.y=p.y-0.06
			node.rotation.y=atan2(inward.x,inward.z)
		for edge in [-1.0,1.0]:
			var p: Vector3 = a+tangent*HALF_WIDTH*edge
			var q: Vector3 = b+tangent*HALF_WIDTH*edge
			_beam(root,p+Vector3.DOWN*0.20,q+Vector3.DOWN*0.20,Vector2(0.12,0.42),iron,"ContinuousStringer")
			for y in [0.52,1.04]: _beam(root,p+Vector3.UP*y,q+Vector3.UP*y,Vector2(0.065,0.065),iron,"Handrail")
			for post in 7:
				var at := p.lerp(q,float(post)/6)
				_beam(root,at-Vector3.UP*0.35,at+Vector3.UP*1.04,Vector2(0.07,0.07),iron,"RailPost")
			var guard := ShoreGeometry.add_box_collider(root,"StairGuard",(p+q)*0.5+Vector3.UP*0.44,Vector3(0.13,0.88,p.distance_to(q)))
			guard.basis=Basis.looking_at((q-p).normalized(),Vector3.UP)
	# Intermediate landing remains below water, with continuous edge protection.
	var landing := BoxMesh.new(); landing.size=Vector3(HALF_WIDTH*2,0.18,2.8)
	var landing_node := ShoreGeometry.add_static_mesh(root,"SubmergedLanding",landing,tread,true)
	landing_node.position=(middle_a+middle_b)*0.5-Vector3.UP*0.09
	landing_node.rotation.y=atan2(inward.x,inward.z)
	for edge in [-1.0,1.0]:
		for y in [0.52,1.04]: _beam(root,middle_a+tangent*HALF_WIDTH*edge+Vector3.UP*y,middle_b+tangent*HALF_WIDTH*edge+Vector3.UP*y,Vector2(0.065,0.065),iron,"LandingRail")
		var guard := ShoreGeometry.add_box_collider(root,"LandingGuard",(middle_a+middle_b)*0.5+tangent*HALF_WIDTH*edge+Vector3.UP*0.44,Vector3(0.13,0.88,2.9))
		guard.rotation.y=atan2(inward.x,inward.z)
	# Three braced bents take the entry/landing loads into the sediment.
	for at in [top,middle_a,middle_b]:
		var ground := ShoreBasinFloor.height(Vector2(at.x,at.z),Vector2(top.x,top.z),Vector2(socket.x,socket.z))
		for edge in [-1.0,1.0]:
			var head: Vector3=at+tangent*1.45*edge-Vector3.UP*0.22
			var foot := Vector3(head.x,ground-0.4,head.z)
			_beam(root,foot,head,Vector2(0.22,0.22),iron,"BedAnchoredColumn")
			_beam(root,foot,at-tangent*1.45*edge-Vector3.UP*0.22,Vector2(0.09,0.09),iron,"BentCrossBrace")
		_beam(root,at-tangent*1.7-Vector3.UP*0.22,at+tangent*1.7-Vector3.UP*0.22,Vector2(0.22,0.32),iron,"BearingBeam")
	# One deliberately routed armored cable, clamped to the outer stringer.
	for pair in [[top,middle_a],[middle_a,middle_b],[middle_b,finish]]:
		_beam(root,pair[0]+tangent*1.70+Vector3.UP*0.12,pair[1]+tangent*1.70+Vector3.UP*0.12,Vector2(0.04,0.04),iron,"ClampedLampCable")
	for at in [top,middle_b,finish]:
		var p: Vector3=at+tangent*1.53+Vector3.UP*0.82
		var housing := BoxMesh.new(); housing.size=Vector3(0.16,0.24,0.12)
		var glow := StandardMaterial3D.new(); glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED; glow.albedo_color=Color("c0a681")
		ShoreGeometry.add_static_mesh(root,"ReturnLamp",housing,glow,false).position=p
		var light := OmniLight3D.new(); light.position=p; light.light_color=Color("b9a48a"); light.light_energy=2.4; light.omni_range=12.0
		root.add_child(light)
	support.generate_normals()
	var collision := ShoreGeometry.add_static_mesh(root,"SubmergedStairSupport",support.commit(),tread,true)
	collision.visible=false
	collision.get_child(0).set_meta("footstep_surface","metal")
	return points

static func _beam(parent: Node3D,a: Vector3,b: Vector3,size: Vector2,material: Material,label: String) -> void:
	var mesh := BoxMesh.new(); mesh.size=Vector3(size.x,size.y,a.distance_to(b))
	var node := ShoreGeometry.add_static_mesh(parent,label,mesh,material,false)
	node.position=(a+b)*0.5
	node.basis=Basis.looking_at((b-a).normalized(),Vector3.RIGHT if absf((b-a).normalized().y)>0.99 else Vector3.UP)

static func _quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	ShoreGeometry.add_triangle(st,a,b,c); ShoreGeometry.add_triangle(st,b,d,c)
