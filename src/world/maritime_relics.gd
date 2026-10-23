extends RefCounted

static func build(item: Node3D,id: String) -> void:
	if id in ["green","amber"]:
		var organ:=preload("res://src/world/living_organ.gd").new()
		item.add_child(organ)
		organ.build(id)
		return
	var iron := ShaderMaterial.new()
	iron.shader=load("res://shaders/environment/relic_iron.gdshader")
	if id=="red":
		var fork := (load("res://assets/models/drowned_relic/drowned_relic.glb") as PackedScene).instantiate()
		fork.name="DrownedRitualFork"
		item.add_child(fork)
		var forged := ShaderMaterial.new()
		forged.shader=load("res://shaders/environment/drowned_iron.gdshader")
		for mesh in fork.find_children("*","MeshInstance3D",true,false):
			mesh.material_override=forged
			mesh.create_trimesh_collision()
	elif id=="green":
		var algae := StandardMaterial3D.new()
		algae.albedo_color=Color("39715b")
		algae.emission_enabled=true
		algae.emission=Color("245e42")
		algae.roughness=0.94
		var anchor := Node3D.new()
		anchor.name="CorrodedAnchor"
		item.add_child(anchor)
		anchor.rotation_degrees=Vector3(-18,15,24)
		_rod(anchor,Vector3(0,-0.35,0),Vector3(0,0.5,0),0.06,iron)
		_rod(anchor,Vector3(-0.33,0.29,0),Vector3(0.33,0.29,0),0.055,iron)
		var ring := TorusMesh.new()
		ring.inner_radius=0.082
		ring.outer_radius=0.12
		ring.rings=16
		ring.ring_segments=6
		var eye := ShoreGeometry.add_static_mesh(anchor,"AnchorEye",ring,iron,false)
		eye.position.y=0.58
		eye.rotation.x=PI*0.5
		for side in [-1.0,1.0]:
			var previous := Vector3(0,-0.34,0)
			for i in 8:
				var t := float(i+1)/8.0
				var p := Vector3(side*sin(t*PI*0.5)*0.38,-0.34+(1.0-cos(t*PI*0.5))*0.31,0)
				_rod(anchor,previous,p,0.045,iron)
				previous=p
			var fluke := PrismMesh.new()
			fluke.size=Vector3(0.22,0.23,0.075)
			var tip := ShoreGeometry.add_static_mesh(anchor,"AnchorFluke",fluke,iron,false)
			tip.position=previous+Vector3(-side*0.03,0.06,0)
			tip.rotation.z=side*0.32
		for i in 14:
			var growth := SphereMesh.new()
			growth.radius=0.028+float(i%3)*0.009
			growth.height=growth.radius*1.2
			growth.radial_segments=6
			growth.rings=3
			var fleck := ShoreGeometry.add_static_mesh(anchor,"PhosphorescentBarnacle",growth,algae,false)
			fleck.position=Vector3(sin(i*2.4)*0.057,float(i)/14.0*0.75-0.27,0.051)
	else:
		var glass := StandardMaterial3D.new()
		glass.albedo_color=Color("c58a39")
		glass.emission_enabled=true
		glass.emission=Color("6d3f0f")
		glass.metallic=0.38
		glass.roughness=0.19
		var fragment := Node3D.new()
		fragment.name="CrackedFresnelFragment"
		item.add_child(fragment)
		fragment.rotation_degrees=Vector3(-12,25,-28)
		for ring in 6:
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var r0 := 0.075+float(ring)*0.046
			var r1 := r0+0.039
			for i in 16:
				if i==7 and ring>2: continue # a real missing wedge, not a painted crack
				var a := lerpf(-0.90,0.95,float(i)/16.0)
				var b := lerpf(-0.90,0.95,float(i+1)/16.0)
				var p := Vector3(sin(a)*r0,cos(a)*r0-0.12,0.018)
				var q := Vector3(sin(b)*r0,cos(b)*r0-0.12,0.018)
				var r := Vector3(sin(a)*r1,cos(a)*r1-0.12,0.065)
				var s := Vector3(sin(b)*r1,cos(b)*r1-0.12,0.065)
				ShoreGeometry.add_triangle(st,p,q,r)
				ShoreGeometry.add_triangle(st,q,s,r)
			st.generate_normals()
			ShoreGeometry.add_static_mesh(fragment,"PrismaticGlassRidge",st.commit(),glass,false)
		_rod(fragment,Vector3(-0.28,-0.02,0),Vector3(0.28,-0.02,0),0.035,iron)

static func _rod(parent: Node3D,a: Vector3,b: Vector3,radius: float,material: Material) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius=radius
	mesh.bottom_radius=radius*1.12
	mesh.height=a.distance_to(b)
	mesh.radial_segments=8
	var part := ShoreGeometry.add_static_mesh(parent,"ForgedIron",mesh,material,false)
	part.position=(a+b)*0.5
	part.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
