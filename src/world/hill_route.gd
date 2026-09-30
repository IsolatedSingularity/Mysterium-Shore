class_name ShoreHillRoute
extends Node3D

## Solid timber treads and stringers, batched once; smooth concealed collision
## follows the tread tops so the capsule never needs to jump up individual risers.
var route: PackedVector3Array = []

func build(terrain: ShoreTerrain, road: Callable) -> void:
	name="HillMaintenanceSteps"
	var wood := ShoreGeometry.make_ps1_material(Color("584c39"),Color("202b28"),2.8,0.0,0.48)
	var timber := SurfaceTool.new(); timber.begin(Mesh.PRIMITIVE_TRIANGLES)
	var support := SurfaceTool.new(); support.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in ShoreExperience.HILL_WAYPOINTS:
		var x: float = float(road.call(v.y))+v.x
		var y: float=terrain.ground.height(x,v.y)
		for k in 12:
			y=maxf(y,terrain.ground.height(x+cos(k*TAU/12)*2.0,v.y+sin(k*TAU/12)*2.0))
		route.append(Vector3(x,y+0.35,v.y))
	# Raise entire flights over local terrain ridges, including their full width.
	# A path sampled only along its center can still bury its uphill edge.
	for iteration in 4:
		for j in route.size()-1:
			var a := route[j]; var b := route[j+1]
			var side := Vector3(b.x-a.x,0,b.z-a.z).normalized().cross(Vector3.UP)
			var deficit := 0.0
			for k in 41:
				var t := float(k)/40.0
				var at := a.lerp(b,t)
				for s in [-1.0,0.0,1.0]:
					var sample: Vector3=at+side*1.6*s
					var missing := terrain.ground.height(sample.x,sample.z)+0.45-at.y
					deficit=maxf(deficit,missing/maxf(t,0.1) if j==0 else missing)
			if deficit>0.0:
				if j>0: route[j].y+=deficit
				route[j+1].y+=deficit
	# Bevel the road-to-first-landing transition; the capsule cannot step 35 cm.
	var entry := route[0]-Vector3(4.0,0,0)
	entry.y=0.03
	var landing_edge := route[0]-Vector3(1.5,0,0)
	for lane in [0]:
		var a := entry+Vector3(0,0,-1.25); var b := entry+Vector3(0,0,1.25)
		var c := landing_edge+Vector3(0,0,-1.25); var d := landing_edge+Vector3(0,0,1.25)
		ShoreGeometry.add_triangle(support,a,b,c); ShoreGeometry.add_triangle(support,b,d,c)
		ShoreGeometry.add_triangle(timber,a,b,c); ShoreGeometry.add_triangle(timber,b,d,c)
		ShoreGeometry.add_triangle(timber,a,c,c-Vector3.UP*0.3)
		ShoreGeometry.add_triangle(timber,b,d-Vector3.UP*0.3,d)
	for j in route.size()-1:
		var a := route[j]; var b := route[j+1]
		var direction := Vector3(b.x-a.x,0,b.z-a.z).normalized()
		var side := direction.cross(Vector3.UP)
		var length_xz := Vector2(b.x-a.x,b.z-a.z).length()
		var steps := maxi(1,ceili(length_xz/0.40))
		var distances := [0.0,2.0,length_xz-2.0,length_xz]
		for k in 3:
			var start := a+direction*float(distances[k])
			var finish := a+direction*float(distances[k+1])
			start.y=a.y if k<2 else b.y
			finish.y=a.y if k==0 else b.y
			ShoreGeometry.add_triangle(support,start-side*1.35,start+side*1.35,finish-side*1.35)
			ShoreGeometry.add_triangle(support,start+side*1.35,finish+side*1.35,finish-side*1.35)
		var last := a
		for i in steps:
			var t := float(i+1)/steps
			var next := a.lerp(b,t)
			next.y=lerpf(a.y,b.y,clampf((t*length_xz-2.0)/maxf(1.0,length_xz-4.0),0.0,1.0))
			var center := (last+next)*0.5
			var top := maxf(last.y,next.y)
			_box(timber,Vector3(2.7,0.20,length_xz/steps+0.04),Vector3(center.x,top-0.1,center.z),atan2(direction.x,direction.z))

			if i%9==0:
				for s in [-1.0,1.0]:
					var post: Vector3 = center+side*1.22*s
					var base := terrain.ground.height(post.x,post.z)-0.45
					var high := top+0.9
					_box(timber,Vector3(0.13,high-base,0.13),Vector3(post.x,(base+high)*0.5,post.z),0.0)
			last=next
		for s in [-1.0,1.0]:
			var beam := BoxMesh.new(); beam.size=Vector3(0.13,0.15,a.distance_to(b))
			var transform := Transform3D(Basis.looking_at((b-a).normalized()),(a+b)*0.5+side*1.2*s+Vector3.DOWN*0.27)
			timber.append_from(beam,0,transform)
		# Broad level joints cover switchback corners and their capsule footprint.
		_box(timber,Vector3(3.0,0.22,3.0),a-Vector3.UP*0.11,0.0)
		var body := ShoreGeometry.add_box_collider(self,"TimberLanding",a-Vector3.UP*0.11,Vector3(3,0.22,3))
		body.set_meta("footstep_surface","wood")
	var end := route[-1]
	_box(timber,Vector3(3.0,0.22,3.0),end-Vector3.UP*0.11,0.0)
	var final_landing := ShoreGeometry.add_box_collider(self,"LookoutLanding",end-Vector3.UP*0.11,Vector3(3,0.22,3))
	final_landing.set_meta("footstep_surface","wood")
	# The direction text belongs to a timber sign, not a floating world label.
	var sign_at := route[0]+Vector3(0,1.3,-1.6)
	var sign_base := terrain.ground.height(sign_at.x,sign_at.z)-0.25
	_box(timber,Vector3(0.14,0.75,0.85),sign_at,0.0)
	_box(timber,Vector3(0.14,sign_at.y-sign_base,0.14),Vector3(sign_at.x,(sign_at.y+sign_base)*0.5,sign_at.z),0.0)
	timber.generate_normals(); support.generate_normals()
	ShoreGeometry.add_static_mesh(self,"TimberTreadsAndPosts",timber.commit(),wood,false)
	var collision := ShoreGeometry.add_static_mesh(self,"TrailFooting",support.commit(),wood,true)
	collision.visible=false
	collision.get_child(0).set_meta("footstep_surface","wood")
	# A modest warm lamp at the road makes the branch readable through rain.
	var lamp := OmniLight3D.new(); lamp.position=route[0]+Vector3(0,1.4,0)
	lamp.light_color=Color("c3a06e"); lamp.light_energy=1.4; lamp.omni_range=9.0
	add_child(lamp)
	var sign := Label3D.new(); sign.text="LOOKOUT\n↑"; sign.font_size=28; sign.pixel_size=0.005
	sign.position=sign_at+Vector3(-0.08,0,0); sign.rotation.y=-PI*0.5
	sign.modulate=Color("a7a48c"); sign.outline_size=4
	add_child(sign)

func _box(st: SurfaceTool,size: Vector3,at: Vector3,yaw: float) -> void:
	var mesh := BoxMesh.new(); mesh.size=size
	st.append_from(mesh,0,Transform3D(Basis(Vector3.UP,yaw),at))
