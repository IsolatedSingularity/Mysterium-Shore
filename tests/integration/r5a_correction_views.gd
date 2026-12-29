extends SceneTree
var game: Node3D
var out := "res://artifacts/r5a-correction/final-comparisons/"
var records: Array = []
func _initialize() -> void: run.call_deferred()
func shot(label: String, at: Vector3, target: Vector3) -> void:
	game._frame_target(at,target)
	for i in 8:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+label+"-"+str(root.content_scale_size.y)+"p.png")
	records.append({"view":label,"camera":str(game.get_node("Player/FirstPersonCamera").global_transform),"fov":71,"size":str(root.content_scale_size),"weather_clock":110.0,"wetness":.65,"film":.35,"shader_time_frozen":true})
func run() -> void:
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate();root.add_child(game)
	while not game.atmosphere_ready:await process_frame
	var player=game.get_node("Player");player._automated_input=true
	game._qa_daylight=.26;game._progression.set_process(false);game._progression.force_influence_for_qa(0.0)
	game._weather.set_qa_weather_clock(110.0);game._weather._wetness=.65;game._weather._film=.35;game._weather._apply_weather()
	for i in 4:await physics_frame
	paused=true
	Engine.time_scale=0.0
	DirAccess.make_dir_recursive_absolute(out)
	var ocean=game.get_node("ShoreWorld/Ocean")
	var eye=ocean.signals.amber.node.get_node("LivingEye")
	eye.globe.quaternion=Quaternion.IDENTITY
	var preview=ocean.signals.green.node.get_node("LivingBrain")
	var brain=preload("res://src/world/living_organ.gd").new();preview.get_parent().add_child(brain);brain.build("green","res://tests/fixtures/r5a_baseline_brain.glb")
	brain.global_position=preview.global_position
	var old_low:=0.0
	for mesh:MeshInstance3D in brain.model.find_children("*","MeshInstance3D",true,false):old_low=minf(old_low,mesh.get_aabb().position.y)
	brain.global_position.y=game.get_node("ShoreWorld/Terrain").ground.height(brain.global_position.x,brain.global_position.z)-old_low-.07
	preview.visible=false
	for organ in [eye,brain,preview]:
		for mat in organ.materials:mat.set_shader_parameter("organ_clock",2.0)
	for size in [Vector2i(480,270),Vector2i(640,360)]:
		root.content_scale_size=size;DisplayServer.window_set_size(size)
		var target:Vector3=eye.global_position
		for mode in [0,1,2,3]:
			for mat in eye.materials:
				mat.shader=preload("res://tests/fixtures/r5a_rejected_organ.gdshader") if mode==3 else preload("res://shaders/environment/living_organ.gdshader")
				mat.set_shader_parameter("censored",mode!=0);mat.set_shader_parameter("treatment",mode)
			for view in ["context","pickup"]:
				var offset:=Vector3(3.5,1,4) if view=="context" else Vector3(1.3,.15,1.3)
				await shot("eye-"+view+"-"+["uncensored","tissue","quantized","rejected-shader"][mode],target+offset,target)
		for mat in eye.materials:mat.shader=preload("res://shaders/environment/living_organ.gdshader");mat.set_shader_parameter("treatment",1)
		for source in [brain,preview]:
			brain.visible=source==brain;preview.visible=source==preview
			for censored in [false,true]:
				source.set_censored(censored)
				var label:String="brain-"+("old" if source==brain else "hra")+("-censored" if censored else "-uncensored")
				var point:Vector3=ocean.signals.green.node.global_position+Vector3.UP*.5
				await shot(label+"-context",point+Vector3(5,1.1,2),point)
				await shot(label+"-pickup",point+Vector3(1.8,-.15,1),point)
	FileAccess.open(out+"manifest.json",FileAccess.WRITE).store_string(JSON.stringify(records,"  "))
	paused=false
	Engine.time_scale=1.0
	print("CORRECTION_COMPARISONS_COMPLETE matched within run; frozen clocks; no acceptance")
	await game._quit_cleanly(0)
