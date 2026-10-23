extends SceneTree
var game: Node3D
var out := "res://artifacts/r5a-final/brain-matched-final/"
var records: Array = []
func _initialize() -> void: run.call_deferred()
func shot(label: String, at: Vector3, target: Vector3) -> void:
	game._frame_target(at,target)
	var camera=game.get_node("Player/FirstPersonCamera")
	camera.global_position=at;camera.look_at(target)
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+label+"-"+str(root.content_scale_size.y)+"p.png")
	records.append({"view":label,"camera":str(game.get_node("Player/FirstPersonCamera").global_transform),"size":str(root.content_scale_size),"fov":71,"weather_clock":110,"ocean_clock":game.get_node("ShoreWorld/Ocean")._clock})
func run() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="): out=arg.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready: await process_frame
	var player=game.get_node("Player");player._automated_input=true
	game._qa_daylight=.26;game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110);game._weather._wetness=.65;game._weather._film=.35;game._weather._apply_weather()
	var ocean=game.get_node("ShoreWorld/Ocean")
	ocean._clock=2.0;ocean._physics_process(0);ocean._boat._physics_process(0)
	var eye=ocean.signals.amber.node.get_node("LivingEye")
	var brain=ocean.signals.green.node.get_node("LivingBrain")
	brain._process(0)
	eye.globe.quaternion=Quaternion.IDENTITY
	for organ in [eye,brain]:
		for mat in organ.materials: mat.set_shader_parameter("organ_clock",2.0)
	paused=true;Engine.time_scale=0

	var document:=GLTFDocument.new();var state:=GLTFState.new()
	assert(document.append_from_file("res://artifacts/r5a-final/baseline-brain.glb",state)==OK)
	var old=document.generate_scene(state);ocean.add_child(old)
	var shader:=Shader.new();shader.code=FileAccess.get_file_as_string("res://artifacts/r5a-final/baseline-organ.gdshader")
	var lowest:=0.0
	for mesh:MeshInstance3D in old.find_children("*","MeshInstance3D",true,false):
		lowest=minf(lowest,mesh.get_aabb().position.y)
		for surface in mesh.mesh.get_surface_count():
			var material:=ShaderMaterial.new();material.shader=shader
			material.set_shader_parameter("tissue",1);material.set_shader_parameter("treatment",1);material.set_shader_parameter("organ_clock",2.0)
			mesh.set_surface_override_material(surface,material)
	old.position=Vector3(-26,game.get_node("ShoreWorld/Terrain").ground.height(-26,28)-lowest-.07,28)
	var at:=Vector3(-4,.8,31);var target:=Vector3(-18,-2.3,28)
	root.content_scale_size=Vector2i(480,270);DisplayServer.window_set_size(Vector2i(480,270))
	var final_anchor:Vector3=ocean.signals.green.node.position
	ocean.signals.green.node.position=old.position
	brain.visible=false;old.visible=true
	await shot("brain-before-reconstructed",at,target)
	ocean.signals.green.node.position=final_anchor
	old.visible=false;brain.visible=true
	await shot("brain-after",at,target)
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
	print("BRAIN_FIXED_COMPARISON_COMPLETE")
	paused=false;Engine.time_scale=1
	await game._quit_cleanly(0)
