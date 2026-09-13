extends Node3D

## A continuous maintenance gallery cut into the shaft, with a way back out.
var route_points: PackedVector3Array = []
var _stone: ShaderMaterial
var _iron: StandardMaterial3D

func build(abyss: ShoreAbyss) -> void:
	name = "DescentRoute"
	_stone = ShaderMaterial.new()
	_stone.shader = load("res://shaders/environment/abyss_ground.gdshader")
	_stone.set_shader_parameter("industrial",1.0)
	_iron = StandardMaterial3D.new()
	_iron.albedo_color = Color("25272d")
	_iron.roughness = 0.58
	_iron.metallic = 0.65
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
	route_points.append(Vector3(float(abyss._road_curve.call(140.0)),0.025,140.0))
	for i in 641:
		route_points.append(abyss.route_point(float(i)/640.0))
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
		_solid_deck(deck,a,tread_end,side,2.2)
		# Continuous guard support along the exposed inner edge.
		var guard := ShoreGeometry.add_box_collider(self,"GalleryGuard",(a+b)*0.5-side*2.17+Vector3.UP*0.43,Vector3(0.16,0.86,a.distance_to(b)+0.12))
		guard.rotation.y=atan2((b-a).x,(b-a).z)
		var inner_guard := ShoreGeometry.add_box_collider(self,"InnerGalleryGuard",(a+b)*0.5+side*2.17+Vector3.UP*0.43,Vector3(0.16,0.86,a.distance_to(b)+0.12))
		inner_guard.rotation.y=guard.rotation.y
		_tube(metal,a+side*2.1+Vector3.UP*1.02,b+side*2.1+Vector3.UP*1.02,0.045)
		if i%4==0: _tube(metal,a+side*2.1,a+side*2.1+Vector3.UP*1.02,0.042)
		# A low curb remains continuous. Handrails have authored breaks.
		_tube(metal,a-side*2.12+Vector3.UP*0.13,b-side*2.12+Vector3.UP*0.13,0.10)
		if i%36 < 29:
			_tube(metal,a-side*2.1+Vector3.UP*1.02,b-side*2.1+Vector3.UP*1.02,0.045)
			if i%4 == 0:
				_tube(metal,a-side*2.1,a-side*2.1+Vector3.UP*1.02,0.042)
		if i%3 == 0:
			_tube(metal,a-side*2.05+Vector3.UP*0.015,a+side*2.05+Vector3.UP*0.015,0.023)
		if i%22 == 0:
			_lamp(a+side*1.9+Vector3.UP*1.25,i)
	var end := route_points[-1]
	var tangent := (route_points[-1]-route_points[-2]).normalized()
	var side := Vector3(-tangent.z,0,tangent.x).normalized()
	_solid_deck(deck,end,end+tangent*7.0,side,3.4)
	_solid_deck(support,end,end+tangent*7.0,side,3.4)
	_tube(metal,end+tangent*6.8-side*3.3+Vector3.UP,end+tangent*6.8+side*3.3+Vector3.UP,0.065)
	var end_guard := ShoreGeometry.add_box_collider(self,"LandingEndGuard",end+tangent*6.8+Vector3.UP*0.45,Vector3(6.8,0.9,0.13))
	end_guard.rotation.y=atan2(tangent.x,tangent.z)
	_cables(metal,abyss)
	deck.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ContinuousGallery",deck.commit(),_stone,false)
	support.generate_normals()
	var collision_deck := ShoreGeometry.add_static_mesh(self,"GallerySupport",support.commit(),_stone,true)
	collision_deck.visible=false
	metal.generate_normals()
	ShoreGeometry.add_static_mesh(self,"RailsGratingsAndCables",metal.commit(),_iron,false)
	_build_lining(abyss)
	var basin := preload("res://src/world/chasm_basin.gd").new()
	add_child(basin)
	basin.build(abyss,end,tangent,side)

func _solid_deck(st: SurfaceTool,a: Vector3,b: Vector3,side: Vector3,width: float) -> void:
	var p := a-side*width
	var q := a+side*width
	var r := b-side*width
	var s := b+side*width
	var down := Vector3.DOWN*0.85
	_quad(st,p,q,r,s)
	_quad(st,p+down,r+down,p,r)
	_quad(st,q,s,q+down,s+down)
	_quad(st,p+down,q+down,r+down,s+down)
	_quad(st,p,q,p+down,q+down)
	_quad(st,r,r+down,s,s+down)

func _build_lining(abyss: ShoreAbyss) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Incomplete cast concrete collars embedded into excavated rock.
	for level in 7:
		for i in 96:
			if (i*7+level*13)%29 < 5: continue
			var a := TAU*float(i)/96.0
			var b := TAU*float(i+1)/96.0
			var depth := 4.0+float(level)*23.0
			var p := abyss.wall_point(a,depth)
			var q := abyss.wall_point(b,depth)
			var r := abyss.wall_point(a,depth+3.6)
			var s := abyss.wall_point(b,depth+3.6)
			var n0 := Vector3(-sin(a),0,cos(a))*0.6
			var n1 := Vector3(-sin(b),0,cos(b))*0.6
			_quad(st,p+n0,q+n1,r+n0,s+n1)
			_quad(st,p,q,p+n0,q+n1)
			_quad(st,r+n0,s+n1,r,s)
	st.generate_normals()
	ShoreGeometry.add_static_mesh(self,"ConcreteCollars",st.commit(),_stone,true)

func _cables(st: SurfaceTool,abyss: ShoreAbyss) -> void:
	for cable in 24:
		var angle := 0.3+float(cable)*2.39996
		var anchor := abyss.wall_point(angle,3.0+float(cable%4)*17.0)
		var length := 28.0+float((cable*13)%79)
		var previous := anchor
		for j in 24:
			var t := float(j+1)/24.0
			var inward := Vector3(-sin(angle),0,cos(angle))
			var p := anchor+Vector3.DOWN*length*t+inward*sin(t*PI*0.8)*(3.0+float(cable%4)*2.0)
			p += Vector3(cos(angle),0,sin(angle))*sin(t*4.0+float(cable))*t*2.2
			_tube(st,previous,p,0.10+float(cable%3)*0.065)
			previous = p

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
