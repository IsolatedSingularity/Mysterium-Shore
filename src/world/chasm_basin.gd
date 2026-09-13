extends Node3D

## A contained red tidal basin alongside the final gallery, above the open sump.
func build(abyss: ShoreAbyss,end: Vector3,tangent: Vector3,side: Vector3) -> void:
	name="RedTidalBasin"
	var material := ShaderMaterial.new()
	material.shader=load("res://shaders/environment/abyss_ground.gdshader")
	material.set_shader_parameter("industrial",1.0)
	var center := end+side*17.0+tangent*5.0
	center.y=end.y-3.2
	var basin := BoxMesh.new()
	basin.size=Vector3(32,1.0,25)
	var base := ShoreGeometry.add_static_mesh(self,"ContainmentFloor",basin,material,true)
	base.position=center+Vector3.DOWN*1.8
	base.basis=Basis(Vector3.UP,atan2(tangent.x,tangent.z))
	for x in [-16.0,16.0]:
		var wall := BoxMesh.new()
		wall.size=Vector3(0.65,3.6,25)
		var shell := ShoreGeometry.add_static_mesh(base,"RustedBasinWall",wall,material,true)
		shell.position=Vector3(x,1.5,0)
	for z in [-12.5,12.5]:
		var wall := BoxMesh.new()
		wall.size=Vector3(32,3.6,0.65)
		var shell := ShoreGeometry.add_static_mesh(base,"RustedBasinEnd",wall,material,true)
		shell.position=Vector3(0,1.5,z)
	var water := PlaneMesh.new()
	water.size=Vector2(31.4,24.4)
	water.subdivide_width=64
	water.subdivide_depth=48
	var blood := ShaderMaterial.new()
	blood.shader=load("res://shaders/environment/red_tide.gdshader")
	var surface := ShoreGeometry.add_static_mesh(base,"RedWater",water,blood,false)
	surface.position.y=1.7
	# A cantilevered observation pier gives the basin a deliberate endpoint.
	var pier := BoxMesh.new()
	pier.size=Vector3(2.8,0.5,9.5)
	var pier_node := ShoreGeometry.add_static_mesh(self,"ObservationPier",pier,material,true)
	pier_node.position=end+tangent*3.8+side*3.4+Vector3.DOWN*0.22
	pier_node.basis=Basis(Vector3.UP,atan2(side.x,side.z))
	for x in [-1.32,1.32]:
		var bar := BoxMesh.new()
		bar.size=Vector3(0.10,0.10,4.75)
		var rail := ShoreGeometry.add_static_mesh(pier_node,"PierRail",bar,material,false)
		rail.position=Vector3(x,1.2,2.375)
		ShoreGeometry.add_box_collider(pier_node,"PierEdgeSupport",Vector3(x,0.65,2.375),Vector3(0.12,1.25,4.75))
		for z in [0.1,2.3,4.5]:
			var post := BoxMesh.new()
			post.size=Vector3(0.07,1.2,0.07)
			var p := ShoreGeometry.add_static_mesh(pier_node,"PierPost",post,material,false)
			p.position=Vector3(x,0.6,z)
	var end_bar := BoxMesh.new()
	end_bar.size=Vector3(2.7,0.1,0.1)
	var end_rail := ShoreGeometry.add_static_mesh(pier_node,"PierEndRail",end_bar,material,false)
	end_rail.position=Vector3(0,1.2,4.65)
	ShoreGeometry.add_box_collider(pier_node,"PierEndSupport",Vector3(0,0.65,4.65),Vector3(2.8,1.25,0.12))
	var lamp := OmniLight3D.new()
	lamp.position=center+Vector3.UP*8.0
	lamp.light_color=Color("b17963")
	lamp.light_energy=2.1
	lamp.omni_range=38.0
	add_child(lamp)
	# A bent intake pipe and metal ribs explain the man-made containment.
	for i in 5:
		var pipe := CylinderMesh.new()
		pipe.top_radius=0.28
		pipe.bottom_radius=0.28
		pipe.height=6.0+float(i)*0.9
		var intake := ShoreGeometry.add_static_mesh(base,"IntakePipe",pipe,material,true)
		intake.position=Vector3(-13.5+float(i)*1.1,2.3,-11.5)
		intake.rotation.z=0.12
