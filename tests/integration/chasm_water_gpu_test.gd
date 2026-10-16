extends SceneTree
const Boundary := preload("res://src/world/chasm_water_boundary.gd")
var failed := false
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game.process_mode=Node.PROCESS_MODE_DISABLED
	var throat: Mesh=game.get_node("ShoreWorld/Abyss/ExcavatedThroat").mesh
	var boundary := Boundary.new(throat,ShoreAbyss.SEGMENTS)
	var viewport := SubViewport.new(); viewport.size=Vector2i(640,4)
	viewport.own_world_3d=true; viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera := Camera3D.new(); viewport.add_child(camera); camera.make_current()
	var instance := MeshInstance3D.new(); viewport.add_child(instance)
	instance.position=Vector3(0,ShoreRedSeaState.LEVEL,196)
	instance.custom_aabb=AABB(Vector3(-1000,-1000,-1000),Vector3(2000,2000,2000))
	var code := FileAccess.get_file_as_string("res://shaders/environment/red_tide.gdshader").split("void fragment()")[0]
	# Execute the PRODUCTION vertex body, then compare its displaced XYZ before
	# sending each tested vertex to an isolated raster cell for green/red readback.
	code=code.replace("shader_type spatial;","shader_type spatial;\nvarying float qa_ok;")
	code=code.replace("render_mode depth_draw_never, cull_disabled, fog_disabled;","render_mode unshaded, cull_disabled, fog_disabled;")
	code=code.replace("render_mode depth_draw_never, cull_front, fog_disabled;","render_mode unshaded, cull_disabled, fog_disabled;")
	if OS.get_environment("SHORE_TEST_UNDERSIDE")=="1": code="#define WATER_UNDERSIDE\n"+code
	var end := code.rfind("}")
	code=code.left(end)+"\nqa_ok=(abs(length(VERTEX.xz)-UV2.x)<0.001 && abs(at.y-UV2.y)<0.001)?1.0:0.0;\nPOSITION=vec4(UV.y,COLOR.g*2.0-1.0,0.0,1.0);\n}\nvoid fragment(){ALBEDO=vec3(1.0-qa_ok,qa_ok,0.0);}\n"
	var shader := Shader.new(); shader.code=code
	var material := ShaderMaterial.new(); material.shader=shader
	boundary.bind(material); material.set_shader_parameter("waves",PackedVector4Array(ShoreSeaState.WAVES))
	material.set_shader_parameter("red_wave_gain",ShoreRedSeaState.GAIN)
	instance.material_override=material
	var records := []
	for rise in [0.0,6.0,12.0,18.0,24.0]:
		for clock in [0.0,6.3,19.0]:
			ShoreRedSeaState.rise=rise; ShoreRedSeaState.agitation=rise/24.0; ShoreRedSeaState.disturbance_clock=0
			material.set_shader_parameter("rise",rise); material.set_shader_parameter("agitation",rise/24.0)
			material.set_shader_parameter("sea_clock",clock); material.set_shader_parameter("disturbance_age",clock)
			var vertices := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array()
			var colors := PackedColorArray(); var indices := PackedInt32Array()
			for col in 640:
				var angle := TAU*col/640.0; var direction := Vector3(sin(angle),0,-cos(angle))
				var radius := boundary.wave_radius(angle,clock)
				var height := ShoreRedSeaState.height(ShoreAbyss.CENTER+direction*radius,clock)
				var k := vertices.size()
				for corner in [Vector2(0,-1),Vector2(1,-1),Vector2(0,1),Vector2(1,1)]:
					vertices.append(direction*100); uv.append(Vector2(1,-1.0+2.0*(col+corner.x)/640.0))
					uv2.append(Vector2(radius,height))
					colors.append(Color(0,(corner.y+1.0)*0.5,0,1))
				indices.append_array(PackedInt32Array([k,k+2,k+1,k+1,k+2,k+3]))
			var arrays := []; arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX]=vertices; arrays[Mesh.ARRAY_TEX_UV]=uv; arrays[Mesh.ARRAY_TEX_UV2]=uv2
			arrays[Mesh.ARRAY_COLOR]=colors; arrays[Mesh.ARRAY_INDEX]=indices
			var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays); instance.mesh=mesh
			for i in 6: await process_frame
			await RenderingServer.frame_post_draw
			var image := viewport.get_texture().get_image(); var wrong := 0
			for col in 640:
				var color := image.get_pixel(col,2)
				if color.g<0.95 or color.r>0.05: wrong+=1
			records.append({"rise":rise,"clock":clock,"failed_vertices":wrong,"tolerance_m":0.001})
			if wrong>0: failed=true; push_error("R2_GPU_FAIL "+str(records[-1]))
	var path := OS.get_environment("SHORE_R2_RESULT")
	if path.is_empty(): path="res://artifacts/qa/visual/r2-boundary-20261011/gpu-%d.json"%Time.get_ticks_usec()
	var f := FileAccess.open(path,FileAccess.WRITE)
	f.store_string(JSON.stringify({"passed":not failed,"records":records,"renderer":RenderingServer.get_current_rendering_method(),"driver":RenderingServer.get_current_rendering_driver_name()},"  ")); f.close()
	print("R2_GPU_","FAIL" if failed else "PASS"," production_vertex_probes=9600 tolerance=0.001m")
	viewport.queue_free()
	await game._quit_cleanly(2 if failed else 0)
