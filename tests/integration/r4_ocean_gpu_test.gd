extends SceneTree
## Execute the production ocean vertex shader, comparing actual GPU height to physics.
var failed := false
func _initialize() -> void: call_deferred("run")
func run() -> void:
	if DisplayServer.get_name()=="headless": quit(2); return
	var viewport := SubViewport.new(); viewport.size=Vector2i(128,4)
	viewport.own_world_3d=true; viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var camera := Camera3D.new(); viewport.add_child(camera); camera.position=Vector3(0,2,5)
	var instance := MeshInstance3D.new(); viewport.add_child(instance); instance.extra_cull_margin=16384
	var code := FileAccess.get_file_as_string("res://shaders/environment/water.gdshader").split("void fragment()")[0]
	code=code.replace("shader_type spatial;","shader_type spatial;\nvarying float qa_ok;\nvarying float qa_error;")
	code=code.replace("render_mode depth_draw_never, cull_disabled, fog_disabled;","render_mode unshaded, cull_disabled, fog_disabled;")
	var end := code.rfind("}")
	code=code.left(end)+"\nqa_error=world_position.y-UV2.y;qa_ok=abs(qa_error)<0.001?1.0:0.0;\nPOSITION=vec4(UV.x,UV.y,0,1);\n}\nvoid fragment(){ALBEDO=vec3(1.0-qa_ok,qa_ok,clamp(abs(qa_error),0.0,1.0));}\n"
	var shader := Shader.new(); shader.code=code
	var material := ShaderMaterial.new(); material.shader=shader
	material.set_shader_parameter("waves",PackedVector4Array(ShoreSeaState.WAVES)); instance.material_override=material
	var checks := 0
	for clock in [0.0,1.7,12.0,33.0]:
		for wind in [0.12,0.65,1.0]:
			material.set_shader_parameter("sea_clock",clock); material.set_shader_parameter("wind_strength",wind)
			var vertices := PackedVector3Array(); var uv := PackedVector2Array(); var uv2 := PackedVector2Array(); var indices := PackedInt32Array()
			for col in 128:
				var at := Vector3(-14.0-float(col%16)*3.0,ShoreSeaState.LEVEL,-58.0+float(col/16)*24.0)
				var expected := ShoreSeaState.height(at,clock,wind)
				var k := vertices.size()
				for corner in [Vector2(0,-1),Vector2(1,-1),Vector2(0,1),Vector2(1,1)]:
					vertices.append(at); uv.append(Vector2(-1.0+2.0*(col+corner.x)/128.0,corner.y)); uv2.append(Vector2(0,expected))
				indices.append_array(PackedInt32Array([k,k+2,k+1,k+1,k+2,k+3]))
			var arrays := []; arrays.resize(Mesh.ARRAY_MAX)
			arrays[Mesh.ARRAY_VERTEX]=vertices; arrays[Mesh.ARRAY_TEX_UV]=uv; arrays[Mesh.ARRAY_TEX_UV2]=uv2; arrays[Mesh.ARRAY_INDEX]=indices
			var mesh := ArrayMesh.new(); mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays); instance.mesh=mesh
			for i in 4: await process_frame
			await RenderingServer.frame_post_draw
			var image := viewport.get_texture().get_image()
			var wrong := []
			for col in 128:
				var color := image.get_pixel(col,2); checks+=1
				if color.g<0.95 or color.r>0.05: failed=true; wrong.append([col,color])
			if not wrong.is_empty():
				image.save_png("res://artifacts/qa/r4-a/ocean-gpu-failure-%d.png"%Time.get_ticks_usec())
				print("GPU_DIFF ",clock," ",wind," ",wrong)
	print("R4_OCEAN_GPU_","FAIL" if failed else "PASS"," samples=",checks," tolerance_m=0.001")
	quit(2 if failed else 0)
