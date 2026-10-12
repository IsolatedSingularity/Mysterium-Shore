extends "res://tests/integration/flood_intensity_preview.gd"
## SUPPLEMENTAL relocated diagnostics, never the ordinary-input route evidence.
var uniforms := []
func run() -> void:
	out=OS.get_environment("SHORE_FLOOD_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	seed(711)
	game=(load("res://scenes/main.tscn") as PackedScene).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	player=game.get_node("Player"); eye=player.get_node("FirstPersonCamera")
	ritual=game.get_node("ShoreRitual"); ocean=game.get_node("ShoreWorld/Ocean")
	basin=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	RenderingServer.frame_pre_draw.connect(record_uniforms)
	for i in 30: await physics_frame
	var socket: Vector3=basin.approach[-1]
	var outward: Vector3=basin.approach[2]-socket; outward.y=0; outward=outward.normalized()
	player.position=socket+outward*28; player.position.y=ShoreRedSeaState.LEVEL-0.1; player.velocity=Vector3.ZERO
	Input.action_press("swim")
	aim(socket+Vector3.UP*16)
	for i in 150: await physics_frame
	await capture_live("diagnostic-surface-relic")
	var relic: Node3D=ocean.signals.red.node
	var mesh: MeshInstance3D=relic.get_node("DrownedRitualFork").find_children("*","MeshInstance3D",true,false)[0]
	var lower := Vector3.INF; var upper := -Vector3.INF
	var local_vertices: PackedVector3Array=mesh.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for v in local_vertices:
		var p := mesh.to_global(v); lower=lower.min(p); upper=upper.max(p)
	var all_world_bounds := {"min":[lower.x,lower.y,lower.z],"max":[upper.x,upper.y,upper.z],"size":[upper.x-lower.x,upper.y-lower.y,upper.z-lower.z]}
	Input.action_release("swim")
	player.position=socket+outward*9+Vector3.UP*1.65; player.velocity=Vector3.ZERO
	aim(socket+Vector3.UP*0.25)
	for i in 45: await physics_frame
	await capture_live("diagnostic-sediment-contact")
	check(player.underwater_depth>4 and player.is_in_red_water,"diagnostic uses real submersion")
	var landing: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://artifacts/qa/visual/r2-drowned-20261012/final/manifest.json")).frames.filter(func(f): return f.file=="01-last-dry-landing.png")[0]
	var t: Array=landing.state.camera
	var transform := Transform3D(Basis(Vector3(t[0],t[1],t[2]),Vector3(t[3],t[4],t[5]),Vector3(t[6],t[7],t[8])),Vector3(t[9],t[10],t[11]))
	# Project the actual above-water mesh vertices through the recorded 480x270
	# landing camera without moving that camera or changing the rendering recipe.
	var screen_min := Vector2.INF; var screen_max := -Vector2.INF
	var focal := 135.0/tan(deg_to_rad(float(landing.state.fov))*0.5)
	for v in local_vertices:
		var w := mesh.to_global(v)
		if w.y<ShoreRedSeaState.LEVEL: continue
		var p := transform.affine_inverse()*w
		if p.z>=0: continue
		var screen := Vector2(240+p.x*focal/-p.z,135-p.y*focal/-p.z)
		screen_min=screen_min.min(screen); screen_max=screen_max.max(screen)
	var file := FileAccess.open(out+"/manifest.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"diagnostic":true,"placement":"Relocated to declared safe surface and bed-side starts. Live controller/classification/uniforms; no immersion injection. Not route evidence.","frames":records,"render_uniforms":uniforms,"world_bounds":all_world_bounds,"bed_y":socket.y,"buried_vertical_m":socket.y-lower.y,"visible_vertical_m":upper.y-socket.y,"buried_vertical_fraction":(socket.y-lower.y)/(upper.y-lower.y),"landing_above_water_projected_pixels":[screen_max.x-screen_min.x,screen_max.y-screen_min.y],"renderer":RenderingServer.get_current_rendering_method()},"  ")); file.close()
	print("RELIC_DIAGNOSTIC_","FAIL" if failed else "PASS"," bounds=",all_world_bounds," above_water_landing_pixels=",screen_max-screen_min)
	await game._quit_cleanly(2 if failed else 0)

func aim(at: Vector3) -> void:
	var offset := at-eye.global_position
	player.rotation.y=atan2(-offset.x,-offset.z)
	player._camera_pitch=atan2(offset.y,Vector2(offset.x,offset.z).length())

func record_uniforms() -> void:
	if not is_instance_valid(player) or not player.is_physics_processing(): return
	var post_depth: float=game._post_material.get_shader_parameter("underwater_depth")
	var post_red: float=game._post_material.get_shader_parameter("red_water")
	var fog: ShaderMaterial=game.get_node("WeatherDirector")._fog_material
	uniforms.append({"tick":Engine.get_physics_frames(),"eye_y":eye.global_position.y,"water_y":ShoreRedSeaState.height(eye.global_position,ocean._clock),"depth":player.underwater_depth,"red":player.is_in_red_water,"post_depth":post_depth,"post_red":post_red,"fog_immersion":fog.get_shader_parameter("red_immersion"),"fog_waterline":fog.get_shader_parameter("red_waterline")})
	check(post_depth==player.underwater_depth and post_red==float(player.is_in_red_water),"render-time uniform agreement")
