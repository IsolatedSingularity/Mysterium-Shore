extends "res://tests/integration/flood_intensity_preview.gd"
## Diagnostic only: freeze one live scene, compare baseline/candidate shaders.
## Removes between-run GPU-particle variation from dry/ocean preservation checks.
func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out) or DisplayServer.get_name()=="headless": quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	for i in 30: await physics_frame
	await compare("dry")
	player.position=Vector3(-74,-4.4,40); player.velocity=Vector3.ZERO
	for i in 150: await physics_frame
	check(not player.is_in_red_water and player.underwater_depth>0.1,"actual ordinary ocean immersion")
	await compare("ocean")
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"frames":records,"note":"Same live state and frozen particles/TIME. Only dry/ocean shader implementations are swapped; zero red immersion throughout. Supplemental control diagnostic, not underwater acceptance evidence."},"  ")); file.close()
	print("UNDERWATER_CONTROLS_","FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)

func compare(label: String) -> void:
	await process_frame
	game.process_mode=Node.PROCESS_MODE_DISABLED; Engine.time_scale=0
	var screen := game.get_node("PostProcessLayer/PS1ScreenTreatment") as ColorRect
	var fog := eye.get_node("CoastalFogVolume") as MeshInstance3D
	var post_candidate := screen.material as ShaderMaterial
	var fog_candidate := fog.material_override as ShaderMaterial
	check(float(fog_candidate.get_shader_parameter("red_immersion"))==0,"inactive red fog")
	await capture(label+"-candidate")
	screen.material=baseline_material(post_candidate,"postprocess.gdshader")
	fog.material_override=baseline_material(fog_candidate,"coastal_fog.gdshader")
	await capture(label+"-baseline")
	check(records[-1].sha256==records[-2].sha256,label+" pixels changed in identical simulation")
	screen.material=post_candidate; fog.material_override=fog_candidate
	Engine.time_scale=1; game.process_mode=Node.PROCESS_MODE_INHERIT

func baseline_material(candidate: ShaderMaterial, filename: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader=load("res://artifacts/qa/visual/r2-underwater-20261011/control-sources/"+filename)
	material.render_priority=candidate.render_priority
	for uniform in material.shader.get_shader_uniform_list():
		var value: Variant=candidate.get_shader_parameter(uniform.name)
		if value!=null: material.set_shader_parameter(uniform.name,value)
	return material
