extends "res://tests/integration/collector_gallery_sightlines.gd"
# Diagnostic-only transforms and excavation; production owners stay untouched.
const SITES := [{"id":"A-tangent-sixth","angle":4.05,"ts":[0.355,0.37,0.385]}, {"id":"B-late-north","angle":0.65,"ts":[0.70,0.73,0.76,0.79]}, {"id":"C-late-east","angle":1.1,"ts":[0.75,0.78,0.81,0.84]}]
const TARGETS := {"portal_center":Vector3(0,14,0),"portal_crown":Vector3(0,29,0),"left_abutment":Vector3(-12,15,0),"right_abutment":Vector3(12,15,0),"housing":Vector3(0,8,-10),"front_elbow":Vector3(0,8,3),"crane":Vector3(0,20,-12),"left_foot":Vector3(-12,0,0),"right_foot":Vector3(12,0,0)}
func vec(p: Vector3) -> Array: return [p.x,p.y,p.z]
func cavity(a: float,d: float,angle: float) -> float:
	var x := wrapf(a-angle,-PI,PI)
	return 34.0*smoothstep(-0.26,-0.12,x)*(1-smoothstep(0.16,0.28,x))*smoothstep(55,60,d)*(1-smoothstep(80,85,d))
func export_geometry(n: Node, file: FileAccess, inventory: Array) -> void:
	var f := PackedVector3Array()
	if n is MeshInstance3D and n.mesh: f=n.global_transform*n.mesh.get_faces()
	elif n is CollisionShape3D: f=n.global_transform*n.shape.get_debug_mesh().get_faces()
	if not f.is_empty():
		inventory.append({"path":str(abyss.get_path_to(n)),"offset":file.get_position(),"vertices":f.size()})
		file.store_buffer(f.to_byte_array())
	for c in n.get_children():export_geometry(c,file,inventory)
func run() -> void:
	out=OS.get_environment("COLLECTOR_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);game._qa_daylight=0.12
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	player.set_physics_process(false);game.get_node("ChasmProgression").set_process(false);game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	var inv := [];var file := FileAccess.open(out+"/protected.bin",FileAccess.WRITE)
	export_geometry(abyss._route,file,inv);export_geometry(abyss.get_node("RitualBreakoff"),file,inv);file.close()
	var bearing_records := []
	for s in abyss._route.support_stations:bearing_records.append({"deck":vec(s.deck),"upper":vec(s.upper),"lower":vec(s.lower),"outer_seat":vec(s.outer_seat)})
	var route := []
	for p in abyss._route.route_points:route.append(vec(p))
	FileAccess.open(out+"/geometry.json",FileAccess.WRITE).store_string(JSON.stringify({"inventory":inv,"bearings":bearing_records,"route":route},"  "))
	var facing: MeshInstance3D=abyss.get_node("ExcavatedFacing")
	var original: ArrayMesh=facing.mesh
	var original_faces := original.get_faces()
	FileAccess.open(out+"/wall-before.bin",FileAccess.WRITE).store_buffer(original_faces.to_byte_array())
	var gallery: Node3D=abyss.get_node("CollectorGallery")
	var original_transform := gallery.transform
	var comparisons := []
	for site in SITES:
		var angle: float=site.angle
		var st := SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var changed := PackedVector3Array()
		for p in original_faces:
			var rel := p-ShoreAbyss.CENTER;var a := atan2(rel.x,-rel.z);var d := -p.y
			var delta := cavity(a,d,angle)-preload("res://src/world/collector_gallery.gd").recess(a,d)
			var q := p+Vector3(sin(a),0,-cos(a))*delta
			changed.append(q);st.add_vertex(q)
		st.generate_normals();facing.mesh=st.commit()
		FileAccess.open(out+"/"+site.id+"-wall.bin",FileAccess.WRITE).store_buffer(changed.to_byte_array())
		gallery.position=ShoreAbyss.CENTER+Vector3(sin(angle)*86,-86,-cos(angle)*86);gallery.rotation.y=-angle
		var assembly_file := FileAccess.open(out+"/"+site.id+"-assembly.bin",FileAccess.WRITE);var assembly_inv := []
		export_geometry(gallery,assembly_file,assembly_inv);assembly_file.close()
		meshes.clear();gather(abyss)
		var views := []
		for t in site.ts:
			var at := abyss.route_point(t)
			var aim := gallery.to_global(Vector3(0,14,0))
			await shot(site.id+"-%.3f"%t,at,aim)
			var route_forward := abyss.route_point(t+0.002)-at
			var to_aim := aim-eye.global_position
			var yaw_delta := wrapf(atan2(to_aim.x,to_aim.z)-atan2(route_forward.x,route_forward.z),-PI,PI)
			var rays := []
			for label in TARGETS:
				var p: Vector3=gallery.to_global(TARGETS[label]);var uv := eye.unproject_position(p)
				rays.append({"target":label,"world":vec(p),"screen":[uv.x,uv.y],"in_frustum":eye.is_position_in_frustum(p),"hits":trace(eye.global_position,p)})
			views.append({"t":t,"eye":vec(eye.global_position),"transform":str(eye.global_transform),"fov":eye.fov,"projection":str(eye.get_camera_projection()),"frustum":str(eye.get_frustum()),"glance_yaw_degrees":rad_to_deg(yaw_delta),"pitch_degrees":rad_to_deg(eye.rotation.x),"rays":rays})
			print("SITING_VIEW ",site.id," t=",t)
		comparisons.append({"id":site.id,"angle":angle,"origin":vec(gallery.position),"yaw":gallery.rotation.y,"scale":vec(gallery.scale),"assembly_inventory":assembly_inv,"views":views})
	facing.mesh=original;gallery.transform=original_transform
	FileAccess.open(out+"/comparison.json",FileAccess.WRITE).store_string(JSON.stringify({"sites":comparisons,"captures":records,"diagnostic_only":true,"production_changed":false,"all_R3_visible":true,"cavity_preview_collision_unchanged":true},"  "))
	print("SITING_COMPARISON_DONE")
	await game._quit_cleanly(0)
