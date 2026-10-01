extends SceneTree
## Real Compatibility captures plus CPU projection / actual GPU silhouette probes.
const OUT := "res://artifacts/qa/r1-fourth/final/"
var game: Node3D
var tower: ShoreLighthouse
var failed := false
var manifest: Array = []
func _initialize() -> void: call_deferred("run")
func check(ok: bool, message: String) -> void:
	if not ok: failed = true; push_error("R1_RENDER_FAIL " + message)
func run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("R1_RENDER_FAIL real renderer required"); quit(2); return
	DirAccess.make_dir_recursive_absolute(OUT)
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	game._qa_daylight = 0.12
	game.get_node("Player").set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	game.get_node("ShoreRitual").set_physics_process(false)
	game.get_node("HUDLayer/ControlHint").hide()
	tower = game.get_node("ShoreWorld/LighthouseLandmark")
	await shot("00-spawn", Vector3(-5.44,1.08,-31),0,0)
	await shot("01-acquisition",Vector3(1.16,1,100),0.6,0)
	await shot("01-coastal", Vector3(-20, 1, 28), 0, 0)
	await shot("02-watch", Vector3(0, 0.85, 139), 1, 0)
	await shot("03-approach-articulation", Vector3(-60, 1, 100), 0.90, 0)
	await shot("04-finale", Vector3(60, -90, 245), 1, 1)
	await shot("05-oblique-alignment", Vector3(0, 0.85, 139), 1, 0, true)
	await shot("06-finale-oblique", Vector3(60, -90, 245), 1, 1, true)
	await shot("08-descent",game.get_node("ShoreWorld/Abyss").route_point(0.55)+Vector3.UP*0.85,1,0.15)
	await shot("09-chasm",Vector3(60,-110,245),1,0.3)
	await shot("10-chasm-oblique",Vector3(60,-110,245),1,0.3,true)
	await close_joint()
	await gpu_probes()
	var file := FileAccess.open(OUT+"render-manifest.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"created_utc": Time.get_datetime_string_from_system(true), "engine": Engine.get_version_info(), "renderer": RenderingServer.get_current_rendering_method(), "human_approved": false, "frames": manifest}, "  "))
	file.close()
	print("R1_RENDER_", "FAIL" if failed else "PASS", " frames=12 GPU_projection_probes=24")
	await game._quit_cleanly(2 if failed else 0)

func shot(label: String, at: Vector3, influence: float, pressure: float, oblique := false) -> void:
	var eye := game.get_node("Player/FirstPersonCamera") as Camera3D
	eye.position=Vector3(0,ShorePlayer.CAMERA_EYE_HEIGHT,0);eye.rotation=Vector3.ZERO
	tower.set_process(true)
	ShoreRedSeaState.rise = ShoreExperience.FLOOD_RISE_METRES if pressure == 1.0 else 0.0
	ShoreRedSeaState.agitation = pressure
	tower.finale_pressure = pressure
	game._frame_target(at, at+Vector3.FORWARD)
	check(eye.global_position.distance_to(at+Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT)<0.01,label+" camera left playable location")
	game.get_node("ChasmProgression").force_influence_for_qa(influence)
	game._frame_target(at, Vector3(0,50,196) if pressure==1 else tower.get_landmark_target())
	for i in 60: await process_frame
	if oblique:
		# Freeze the actual runtime pose/compression, then move ONLY the QA camera
		# in render space to expose sockets and the optical beam. Not a play view.
		tower.set_process(false)
		var head := tower._watch_origin.global_position
		eye.global_position = head + Vector3(120000,70000,140000)*tower.render_scale*tower.apparent_scale
		eye.look_at((head+tower._spine[4].global_position)*0.5, Vector3.UP)
		for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	check(frame.get_width()==480 and frame.get_height()==270, label+" dimensions")
	check(frame.save_png(OUT+label+".png")==OK, label+" save")
	manifest.append({"file": label+".png", "watch": influence, "pressure": pressure, "camera": str(eye.global_transform), "optical": str(tower._watch_origin.global_transform), "diagnostic_camera": oblique,"watcher":str(tower._watcher_position),"head_pose":str(tower._head_pose),"spine_angles":str(tower._spine_angles),"fov":eye.fov})
	print("R1_CAPTURE ", label)

func close_joint()->void:
	tower.finale_pressure=0
	tower.update_abyss_watch(0,Vector3(-5.44,1.72,-31))
	tower.set_process(false)
	var eye:=game.get_node("Player/FirstPersonCamera") as Camera3D
	var joint:Vector3=tower._spine[4].global_position
	eye.global_position=joint+Vector3(65000,-20000,-60000)*tower.render_scale*tower.apparent_scale
	eye.look_at(joint,Vector3.UP)
	for i in 3:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT+"07-joint-close.png")
	manifest.append({"file":"07-joint-close.png","diagnostic_camera":true,"camera":str(eye.global_transform)})

func gpu_probes() -> void:
	# Use the exact production vertex source with a white diagnostic fragment.
	# Comparing projected mesh extrema against actual pixels catches transform,
	# compression and culling disagreement without treating green tests as art.
	var vp := SubViewport.new()
	vp.size = Vector2i(480, 270)
	vp.own_world_3d = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color.BLACK
	vp.add_child(environment)
	var eye := Camera3D.new()
	eye.far = 240000
	vp.add_child(eye)
	eye.make_current()
	var rig := ShoreLighthouse.new()
	vp.add_child(rig)
	rig.build()
	rig.set_process(false)
	rig._contact_light.visible = false
	rig._reef_root.visible = false
	var shader := Shader.new()
	var source := FileAccess.get_file_as_string(ShoreLighthouse.MONOLITH_SHADER_PATH)
	shader.code = source.substr(0, source.find("void fragment()"))+"void fragment() { ALBEDO = vec3(1.0); }"
	var beam_shader := Shader.new()
	var beam_source := FileAccess.get_file_as_string(ShoreLighthouse.BEAM_SHADER_PATH)
	beam_shader.code = beam_source.substr(0, beam_source.find("void fragment()"))+"void fragment() { ALBEDO = vec3(1.0); }"
	var beam_material := ShaderMaterial.new()
	beam_material.shader = beam_shader
	var material := ShaderMaterial.new()
	material.shader = shader
	var meshes := rig._rig.find_children("*", "MeshInstance3D", true, false)
	for mesh in meshes:
		mesh.visible = false
		mesh.material_override = beam_material if mesh.name == "LighthouseBeam" else material
	for spec in [[0.0, 0.0], [1.0, 0.0], [1.0, 1.0]]:
		eye.position = Vector3(60, -90, 245)
		rig.finale_pressure = spec[1]
		rig.update_abyss_watch(spec[0], eye.position)
		for label in ["LowerMasonry", "SpineSection0", "SpineSection4", "SpineSection7", "GalleryDeck", "LanternRoom", "GalleryCorbel", "LighthouseBeam"]:
			var mesh := rig._rig.find_child(label, true, false) as MeshInstance3D
			check(mesh != null, "missing probe mesh "+label)
			mesh.visible = true
			var center := mesh.global_transform * mesh.mesh.get_aabb().get_center()
			# Camera offset is independent of target: exposes the full head/beam
			# transform and prevents an on-axis aim test from hiding disagreement.
			eye.global_position = center + Vector3(1700, 1100, 2500) * maxf(1.0, (mesh.mesh.get_aabb().size*rig.render_scale*rig.apparent_scale).length()/2000.0)
			eye.look_at(center, Vector3.UP)
			var expected := raster_bounds(mesh, eye)
			for i in 3: await process_frame
			await RenderingServer.frame_post_draw
			var frame := vp.get_texture().get_image()
			var lo := Vector2i(480,270)
			var hi := Vector2i(-1,-1)
			for y in 270:
				for x in 480:
					if frame.get_pixel(x,y).r > 0.5:
						lo = lo.min(Vector2i(x,y)); hi = hi.max(Vector2i(x,y))
			check(hi.x >= 0, "GPU culled "+label)
			var clipped_lo := expected.position
			var clipped_hi := expected.end
			check(Vector2(lo).distance_to(clipped_lo)<=1.5 and Vector2(hi).distance_to(clipped_hi)<=1.5, "CPU/GPU silhouette mismatch "+label+" expected="+str(expected)+" actual="+str(lo)+".."+str(hi))
			manifest.append({"probe":label, "watch":spec[0], "pressure":spec[1], "CPU_bounds":str(expected), "GPU_min":str(lo), "GPU_max":str(hi)})
			mesh.visible = false
	vp.queue_free()
	await process_frame

func raster_bounds(mesh: MeshInstance3D, eye: Camera3D) -> Rect2:
	# Rasterize actual triangles at pixel centers. Vertex extrema overestimate
	# coverage of subpixel spires/rails and are not a valid silhouette oracle.
	var lo := Vector2(480, 270)
	var hi := Vector2(-1, -1)
	var faces := mesh.mesh.get_faces()
	for i in range(0, faces.size(), 3):
		var a := eye.unproject_position(mesh.global_transform * faces[i])
		var b := eye.unproject_position(mesh.global_transform * faces[i+1])
		var c := eye.unproject_position(mesh.global_transform * faces[i+2])
		var lower := a.min(b).min(c).floor().clamp(Vector2.ZERO, Vector2(479,269))
		var upper := a.max(b).max(c).ceil().clamp(Vector2.ZERO, Vector2(479,269))
		if absf((b-a).cross(c-a))<0.0001: continue
		for y in range(int(lower.y), int(upper.y)+1):
			for x in range(int(lower.x), int(upper.x)+1):
				var p := Vector2(x+0.5, y+0.5)
				var e0 := (b-a).cross(p-a)
				var e1 := (c-b).cross(p-b)
				var e2 := (a-c).cross(p-c)
				if (e0>=0 and e1>=0 and e2>=0) or (e0<=0 and e1<=0 and e2<=0):
					lo = lo.min(Vector2(x,y)); hi = hi.max(Vector2(x,y))
	return Rect2(lo, hi-lo)
