extends SceneTree
## Actual Compatibility renderer diagnostic. Not normal gameplay evidence.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	root.content_scale_size=Vector2i(480,270)
	var stage:=Node3D.new()
	root.add_child(stage)
	var environment:=WorldEnvironment.new()
	environment.environment=Environment.new()
	environment.environment.background_mode=Environment.BG_COLOR
	environment.environment.background_color=Color(0.19,0.20,0.21)
	environment.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color=Color.WHITE
	environment.environment.ambient_light_energy=0.6
	stage.add_child(environment)
	var key:=DirectionalLight3D.new()
	key.rotation_degrees=Vector3(-38,-32,0)
	key.light_energy=1.4
	stage.add_child(key)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.fov=71
	camera.current=true
	var output:="res://artifacts/r5a-review/neutral/"
	DirAccess.make_dir_recursive_absolute(output)
	for organ in ["eye","brain"]:
		# Load glTF bytes explicitly because proof assets are outside production imports.
		var state:=GLTFState.new()
		var document:=GLTFDocument.new()
		var error:=document.append_from_file("res://artifacts/r5a-review/neutral-assets/"+organ+".glb",state)
		if error!=OK:
			push_error("Anatomy proof load failed: "+organ)
			quit(2)
			return
		var model:=document.generate_scene(state)
		stage.add_child(model)
		var distance:=1.5 if organ=="eye" else 3.0
		for side in ["front","oblique"]:
			camera.position=Vector3(0,0.10,distance) if side=="front" else Vector3(distance*0.65,distance*0.40,distance*0.82)
			camera.look_at(Vector3.ZERO)
			for i in 12:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png(output+organ+"-"+side+"-270p.png")
		stage.remove_child(model)
		model.free()
	print("NEUTRAL_ANATOMY_CAPTURE_PASS diagnostic only")
	quit()
