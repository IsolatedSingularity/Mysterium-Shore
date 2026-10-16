extends "res://tests/integration/old_b_integrated_preview.gd"
## Explicit off-route diagnostic. Same cameras for old B and candidate.
func run() -> void:
	out=OS.get_environment("COMPOSITION_OUT");mode="B"
	if out.is_empty() or DirAccess.dir_exists_absolute(out):quit(2);return
	DirAccess.make_dir_recursive_absolute(out);seed(711)
	game=load("res://scenes/main.tscn").instantiate();root.add_child(game);game._qa_daylight=0.12
	player=game.get_node("Player");eye=player.get_node("FirstPersonCamera");abyss=game.get_node("ShoreWorld/Abyss")
	for i in 30:await physics_frame
	abyss.get_node("CollectorGallery").hide()
	study=Node3D.new();abyss.add_child(study)
	parts=JSON.parse_string(FileAccess.get_file_as_string("res://docs/reviews/nihei-composition-20261015/concepts.json")).B.parts
	for part in parts:add_part(part)
	player.set_physics_process(false);game.get_node("ChasmProgression").set_process(false);game.get_node("ChasmProgression").force_influence_for_qa(1.0)
	await shot("DIAGNOSTIC-rock-civil-machine",Vector3(52,-85,177),Vector3(77,-83,207))
	await shot("DIAGNOSTIC-saddle",Vector3(57,-83,199),Vector3(65,-83,206))
	var imported := []
	for mesh_node in abyss.find_children("*","MeshInstance3D",true,false):
		if not "OldBIntegrated" in str(mesh_node.get_path()) or not mesh_node.mesh:continue
		for i in mesh_node.mesh.get_surface_count():
			var arrays: Array=mesh_node.mesh.surface_get_arrays(i)
			imported.append({"node":str(mesh_node.get_path()),"surface":i,"vertices":arrays[Mesh.ARRAY_VERTEX].size(),"normals":arrays[Mesh.ARRAY_NORMAL].size(),"uvs":arrays[Mesh.ARRAY_TEX_UV].size(),"tangents":arrays[Mesh.ARRAY_TANGENT].size() if arrays[Mesh.ARRAY_TANGENT]!=null else 0})
	write_json("manifest.json",{"mode":OS.get_environment("OLD_B_MODE"),"frames":records,"imported":imported,"policy":"Off-route diagnostic only. Fixed camera pair; no gameplay-visibility or player-access claim."})
	await game._quit_cleanly(0)
