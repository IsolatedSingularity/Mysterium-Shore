extends "res://tests/integration/collector_gallery_siting_oriented.gd"
## TEMPORARY DESIGN HARNESS ONLY. Not loaded by the game or any production owner.
var study: Node3D
var mode := "survey"
var before := {}
var after := {}
var parts := []
func hash_value(value: Variant) -> String:
	var h := HashingContext.new();h.start(HashingContext.HASH_SHA256);h.update(var_to_bytes(value));return h.finish().hex_encode()
func identity(n: Node, result: Dictionary) -> void:
	if n is MeshInstance3D and n.mesh: result[str(abyss.get_path_to(n))]=hash_value([n.transform,n.mesh.get_faces(),n.visible])
	elif n is CollisionShape3D:result[str(abyss.get_path_to(n))]=hash_value([n.transform,n.shape.get_debug_mesh().get_faces(),n.disabled])
	for c in n.get_children():identity(c,result)
func preserved() -> Dictionary:
	var result := {}
	for n in [abyss._route,abyss.get_node("RitualBreakoff"),abyss.get_node("ExcavatedThroat"),abyss.get_node("IndustrialInstallation")]:identity(n,result)
	return result
func run() -> void:
	out=OS.get_environment("COMPOSITION_OUT");mode=OS.get_environment("COMPOSITION_MODE")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);game._qa_daylight=0.12
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	before=preserved()
	if mode=="survey":
		var inventory := [];var file := FileAccess.open(out+"/protected.bin",FileAccess.WRITE)
		export_geometry(abyss._route,file,inventory);export_geometry(abyss.get_node("RitualBreakoff"),file,inventory);file.close()
		var route := [];var bearings := [];var mounts := [];var rings := []
		for p in abyss._route.route_points:route.append(vec(p))
		for s in abyss._route.support_stations:bearings.append({"deck":vec(s.deck),"upper":vec(s.upper),"lower":vec(s.lower),"outer_seat":vec(s.outer_seat)})
		for m in abyss.get_node("IndustrialInstallation").mounts:mounts.append({"wall":vec(m.wall),"end":vec(m.end),"angle":m.angle,"depth":m.depth})
		var faces: PackedVector3Array=abyss.get_node("ExcavatedFacing").mesh.get_faces()
		FileAccess.open(out+"/wall.bin",FileAccess.WRITE).store_buffer(faces.to_byte_array())
		# Visible facing has clipped triangles. Reconstruct wall_rings from the raw
		# export with repair_composition_survey.py; do not assume grid ordering.
		var installations := []
		for assembly in abyss.get_node("IndustrialInstallation").get_children():
			var bounds := AABB();var first := true
			for c in assembly.get_children():
				if c is MeshInstance3D:
					var b: AABB=c.global_transform*c.get_aabb();bounds=b if first else bounds.merge(b);first=false
			installations.append({"owner":str(assembly.name),"bounds_position":vec(bounds.position),"bounds_size":vec(bounds.size)})
		var terrain := []
		for p in abyss._edge_vertices:terrain.append(vec(p))
		var lines := [];var installation: Node3D=abyss.get_node("IndustrialInstallation")
		for angle in installation.BAY_ANGLES:
			for run in 3:
				var a: float=angle+(run-1)*0.058;var points := []
				for step in 25:points.append(vec(installation._at(a,6.0+step*4.5,12.5+run*1.4)))
				lines.append({"angle":a,"radius":installation.PIPE_RADII[run],"points":points})
		var junctions := {}
		for depth in [68,80,89,108]:junctions[str(depth)]=vec(installation._at(1.162,depth,12.5))
		write_json("atlas.json",{"center":vec(ShoreAbyss.CENTER),"route":route,"bearings":bearings,"mounts":mounts,"wall_rings":rings,"terrain_edge":terrain,"installations":installations,"pressure_lines":lines,"main_line_junctions":junctions,"inventory":inventory,"protected_hashes":before,"water_level":ShoreRedSeaState.LEVEL})
		print("SURVEY_COMPLETE ",route.size()," route points ",bearings.size()," stations ",mounts.size()," industrial mounts")
		await game._quit_cleanly(0);return
	if mode=="C":
		# Historical rejected diagnostic, reproduced separately, never a proposed solution.
		var facing: MeshInstance3D=abyss.get_node("ExcavatedFacing")
		var st := SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for p in facing.mesh.get_faces():
			var rel: Vector3=p-ShoreAbyss.CENTER;var a := atan2(rel.x,-rel.z);var d: float=-p.y
			st.add_vertex(p+Vector3(sin(a),0,-cos(a))*(cavity(a,d,1.1)-preload("res://src/world/collector_gallery.gd").recess(a,d)))
		st.generate_normals();facing.mesh=st.commit()
		var gallery: Node3D=abyss.get_node("CollectorGallery")
		gallery.position=ShoreAbyss.CENTER+Vector3(sin(1.1)*86,-86,-cos(1.1)*86);gallery.rotation.y=-2.2954328825457715
	elif mode in ["A","B"]:
		# Unaccepted collector alone is hidden; every existing industrial batch stays visible.
		abyss.get_node("CollectorGallery").hide()
		study=Node3D.new();study.name="TEMPORARY_BLOCKOUT_"+mode;abyss.add_child(study)
		parts=JSON.parse_string(FileAccess.get_file_as_string("res://docs/reviews/nihei-composition-20261015/concepts.json"))[mode].parts
		for part in parts:add_part(part)
	after=preserved()
	var changes := []
	for key in before:
		if before[key]!=after.get(key):changes.append(key)
	write_json("preservation.json",{"records":before.size(),"changed":changes,"before":before,"after":after,"excavated_facing_unchanged":mode!="C","noncolliding_temporary_study":true})
	if not changes.is_empty():push_error("Protected identity changed");await game._quit_cleanly(2);return
	if "--walk" in OS.get_cmdline_user_args():await walk();return
	player.set_physics_process(false);game.get_node("ChasmProgression").set_process(false);game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	var aim := ShoreAbyss.CENTER+Vector3(sin(3.2)*98,-71,-cos(3.2)*98)
	await shot("01-shaft-rim",abyss.route_point(0.015),aim)
	await shot("02-r3-landing",outer_lane(0.370),aim)
	await shot("03-lower-stair",abyss.route_point(0.77),aim+Vector3.UP*5)
	await shot("04-cross-shaft",abyss.route_point(0.585),aim)
	for t in [0.75,0.78,0.81,0.84]:await shot("approach-%.3f"%t,abyss.route_point(t),ShoreAbyss.CENTER+Vector3(sin(1.1)*86,-72,-cos(1.1)*86))
	# Supplemental route-tangent views, identical across alternatives, no hero targeting.
	for t in [0.37,0.585,0.75,0.78,0.81,0.94,0.985]:
		var at := abyss.route_point(t)
		var direction := (abyss.route_point(t+0.002)-at);direction.y=0;direction=direction.normalized()
		await shot("forward-%.3f"%t,at,at+Vector3.UP*1.49+direction*30+Vector3.DOWN*5.29)
		if t in [0.585,0.81,0.94]:await shot("return-%.3f"%t,at,at+Vector3.UP*1.49-direction*30+Vector3.UP*5.29)
	write_json("manifest.json",{"mode":mode,"frames":records,"clock_policy":"Inherited fixed TIME; ocean/weather 48 s. Same shot order. No hero-based camera or fog change.","engine":Engine.get_version_info(),"renderer":RenderingServer.get_current_rendering_method()})
	await game._quit_cleanly(0)
func add_part(p: Dictionary) -> void:
	var mesh: PrimitiveMesh
	var basis := Basis.IDENTITY;var at := Vector3.ZERO
	if p.kind=="box":
		mesh=BoxMesh.new();mesh.size=Vector3(p.size[0],p.size[1],p.size[2]);at=Vector3(p.at[0],p.at[1],p.at[2]);basis=Basis(Vector3.UP,p.get("yaw",0.0))
	else:
		var a := Vector3(p.a[0],p.a[1],p.a[2]);var b := Vector3(p.b[0],p.b[1],p.b[2]);var y := (b-a).normalized()
		var x := y.cross(Vector3.UP).normalized() if absf(y.y)<0.98 else Vector3.RIGHT
		basis=Basis(x,y,x.cross(y));at=(a+b)*0.5
		mesh=CylinderMesh.new();mesh.top_radius=p.radius;mesh.bottom_radius=p.radius;mesh.height=a.distance_to(b);mesh.radial_segments=16;mesh.rings=1
	var mat := StandardMaterial3D.new();mat.albedo_color=Color(p.color);mat.roughness=0.9
	var node := MeshInstance3D.new();node.name=p.id;node.mesh=mesh;node.material_override=mat;node.transform=Transform3D(basis,at);node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;study.add_child(node)
func write_json(file: String,value: Variant) -> void:FileAccess.open(out+"/"+file,FileAccess.WRITE).store_string(JSON.stringify(value,"  "))
func walk() -> void:
	player.position=abyss.route_point(0.735)+Vector3.UP*0.85;player.velocity=Vector3.ZERO
	for i in 30:await physics_frame
	var index := 473;var direction := 1;var airborne := 0;var complete := false;var frames := 0;var trace_rows := []
	for tick in 4000:
		var target: Vector3=abyss._route.route_points[index];var delta := target-player.position
		if Vector2(delta.x,delta.z).length()<0.65:
			if index==545 and direction==1:direction=-1
			elif index==473 and direction==-1:complete=true;break
			index+=direction
		player.rotation.y=atan2(-delta.x,-delta.z);player._camera_pitch=deg_to_rad(-10 if direction==1 else 10)
		Input.action_press("move_forward");await physics_frame
		if not player.is_on_floor():airborne+=1
		trace_rows.append({"tick":tick,"index":index,"direction":direction,"position":vec(player.position),"floor":player.is_on_floor()})
		if tick%4==0:await save("walk-%04d"%frames);frames+=1
	Input.action_release("move_forward")
	write_json("manifest.json",{"mode":mode,"frames":records,"trace":trace_rows,"complete":complete,"airborne_ticks":airborne,"protocol":"Production controller, initial staging only, route tangent heading, constant -10/+10 pitch, no gaze targets or scripted glance. Selected t=.735..~.85 out and return, not full-route QA.","fps":15,"fixed_fps":60})
	print("STUDY_WALK ",mode," complete=",complete," airborne=",airborne," frames=",frames)
	await game._quit_cleanly(0 if complete and airborne==0 else 2)
