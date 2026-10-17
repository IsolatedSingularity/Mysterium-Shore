extends SceneTree
## Diagnostic only: isolate incident light at the unchanged drainage/rail cameras.
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var out:=OS.get_environment("R4B_RESPONSE_OUT")
	DirAccess.make_dir_recursive_absolute(out)
	var game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready: await process_frame
	game._qa_daylight=0.26;game._weather.set_process(false)
	game._weather._current_rain=0.84;game._weather._film=0.35
	game._weather._apply_weather()
	game.get_node("Player").set_physics_process(false)
	var shader:=Shader.new()
	shader.code='shader_type spatial; render_mode unshaded,cull_disabled; uniform sampler2D panorama:source_color,filter_linear_mipmap; varying vec3 p; void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1)).xyz;} void fragment(){vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);vec3 v=normalize(CAMERA_POSITION_WORLD-p);if(dot(n,v)<0.0)n=-n;vec3 r=reflect(-v,n);vec2 uv=vec2(atan(r.x,r.z)/TAU+0.5,acos(clamp(r.y,-1.0,1.0))/PI);ALBEDO=textureLod(panorama,uv,0.0).rgb;}'
	var mat:=ShaderMaterial.new();mat.shader=shader
	var tex=load("res://assets/sky/cannon_1k.hdr")
	mat.set_shader_parameter("panorama",tex)
	game._weather._pools.get_node("SurveyedShinglePocket").material_override=mat
	game._frame_target(Vector3(-12.30245,-0.12,125.0),Vector3(-12.30245,-1.10,122.0))
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/incident-puddle.png")
	shader.code=shader.code.replace("uv,0.0","uv,3.0")
	for i in 5: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/incident-puddle-lod3.png")
	shader.code=shader.code.replace("uv,3.0","uv,0.0")
	var im: Image=tex.get_image()
	print("HDR_INFO ",im.get_size()," format=",im.get_format()," mips=",im.get_mipmap_count())
	for uv in [Vector2(0.5,0.4),Vector2(0.5,0.1),Vector2(0.25,0.4),Vector2(0.75,0.4)]: print("HDR_SAMPLE ",uv," ",im.get_pixelv(Vector2i(uv*Vector2(im.get_size()))))
	for node in game._world.get_node("Terrain").get_children():
		if node is MeshInstance3D and str(node.name).begins_with("WeatheredRail"): node.material_override=mat
	game._frame_target(Vector3(game._world.road_center(116)-3.4,0.85,116),Vector3(game._world.road_center(118)-9,-0.9,118))
	for i in 30: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/incident-metal.png")
	await game._quit_cleanly(0)
