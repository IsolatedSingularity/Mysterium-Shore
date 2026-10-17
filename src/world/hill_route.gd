class_name ShoreHillRoute
extends Node3D

## Solid timber treads and stringers, batched once; smooth concealed collision
## follows the tread tops so the capsule never needs to jump up individual risers.
var route: PackedVector3Array = []
var _serial := 0

func build(terrain: ShoreTerrain, road: Callable) -> void:
	name="HillMaintenanceSteps"
	var wood := ShaderMaterial.new()
	wood.shader=load("res://shaders/environment/trail_timber.gdshader")
	wood.set_shader_parameter("timber",load("res://assets/textures/environment/r4b/wood_planks_grey_diff_1k.jpg"))
	wood.set_shader_parameter("roughness_map",load("res://assets/textures/environment/r4b/wood_planks_grey_rough_1k.jpg"))
	var timber := SurfaceTool.new(); timber.begin(Mesh.PRIMITIVE_TRIANGLES)
	timber.set_color(Color(0,0.72,0,1)); timber.set_normal(Vector3.UP); timber.set_uv(Vector2.ZERO)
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
		for k in 3:
			var start := a+direction*float(distances[k])
			var finish := a+direction*float(distances[k+1])
			start.y=a.y if k<2 else b.y
			finish.y=a.y if k==0 else b.y
			if k==0: start+=direction*1.65
			if k==2: finish-=direction*1.65
			for sign_side in [-1.0,1.0]:
				for h in [0.48,1.04]:
					_member(timber,start+side*1.26*sign_side+Vector3.UP*h,finish+side*1.26*sign_side+Vector3.UP*h,0.11,0.13)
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
					var high := top+1.10
					_box(timber,Vector3(0.13,high-base,0.13),Vector3(post.x,(base+high)*0.5,post.z),0.0)
			last=next
		for s in [-1.0,1.0]:
			_member(timber,a+side*1.2*s+Vector3.DOWN*0.27,b+side*1.2*s+Vector3.DOWN*0.27,0.18,0.30)
		# Broad level joints cover switchback corners and their capsule footprint.
		_landing_boards(timber,a)
		var body := ShoreGeometry.add_box_collider(self,"TimberLanding",a-Vector3.UP*0.11,Vector3(3,0.22,3))
		body.set_meta("footstep_surface","wood")
	var end := route[-1]
	_landing_boards(timber,end)
	var final_landing := ShoreGeometry.add_box_collider(self,"LookoutLanding",end-Vector3.UP*0.11,Vector3(3,0.22,3))
	final_landing.set_meta("footstep_surface","wood")
	timber.generate_normals(); support.generate_normals()
	ShoreGeometry.add_static_mesh(self,"TimberTreadsAndPosts",timber.commit(),wood,false)
	var collision := ShoreGeometry.add_static_mesh(self,"TrailFooting",support.commit(),wood,true)
	collision.visible=false
	collision.get_child(0).set_meta("footstep_surface","wood")
	# A modest warm lamp at the road makes the branch readable through rain.
	var lamp := OmniLight3D.new(); lamp.position=route[0]+Vector3(0,1.4,0)
	lamp.light_color=Color("c3a06e"); lamp.light_energy=1.4; lamp.omni_range=9.0
	add_child(lamp)

func _landing_boards(st: SurfaceTool,at: Vector3) -> void:
	for i in 13:
		_box(st,Vector3(3.0,0.22,3.0/13-0.008),at+Vector3(0,-0.11,-1.5+(i+0.5)*3.0/13),0.0)

func _box(st: SurfaceTool,size: Vector3,at: Vector3,yaw: float) -> void:
	_timber_box(st,size,Transform3D(Basis(Vector3.UP,yaw),at),0 if size.x>size.y else 1,0.72)

func _member(st: SurfaceTool,a: Vector3,b: Vector3,width: float,depth: float) -> void:
	_timber_box(st,Vector3(width,depth,a.distance_to(b)),Transform3D(Basis.looking_at((b-a).normalized()),(a+b)/2),2,0.68)

func _timber_box(st: SurfaceTool,size: Vector3,pose: Transform3D,grain_axis: int,tint: float) -> void:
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
		st.set_uv(Vector2(u,length_uv))
		st.set_color(Color(1.0 if end else 0.0,tint,0,1))
		st.set_normal((pose.basis*n).normalized())
		st.add_vertex(pose*v)
