extends SceneTree
func _initialize() -> void: run.call_deferred()
func run() -> void:
	var stage := Node3D.new();root.add_child(stage)
	var env := WorldEnvironment.new();env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR;env.environment.background_color=Color(.19,.20,.21)
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;env.environment.ambient_light_color=Color.WHITE;env.environment.ambient_light_energy=.6
	stage.add_child(env)
	var key:=DirectionalLight3D.new();key.rotation_degrees=Vector3(-38,-32,0);key.light_energy=1.4;stage.add_child(key)
	var camera:=Camera3D.new();camera.fov=71;stage.add_child(camera);camera.current=true
	var out:="res://artifacts/r5a-correction/neutral-complete/";DirAccess.make_dir_recursive_absolute(out)
	for asset in ["eye","brain","brain-baseline"]:
		var id := "amber" if asset=="eye" else "green"
		var organ=preload("res://src/world/living_organ.gd").new();stage.add_child(organ);organ.build(id,"res://tests/fixtures/r5a_baseline_brain.glb" if asset=="brain-baseline" else asset)
		organ.set_physics_process(false);organ.rotation=Vector3.ZERO;organ.set_censored(false)
		var distance:=1.5 if id=="amber" else 3.0
		for size in [Vector2i(480,270),Vector2i(640,360)]:
			root.content_scale_size=size;DisplayServer.window_set_size(size)
			for side in ["front","oblique","side","rear"]:
				camera.position=Vector3(0,.1,distance) if side=="front" else (Vector3(distance*.65,distance*.4,distance*.82) if side=="oblique" else (Vector3(distance,0,0) if side=="side" else Vector3(distance*.6,.25,-distance)))
				camera.look_at(Vector3.ZERO)
				for i in 12:await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(out+asset+"-"+side+"-"+str(size.y)+"p.png")
		stage.remove_child(organ);organ.free()
	print("CORRECTION_NEUTRAL_COMPLETE diagnostic lighting; no visual acceptance")
	quit()
