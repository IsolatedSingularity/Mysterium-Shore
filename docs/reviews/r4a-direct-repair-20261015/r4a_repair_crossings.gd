extends SceneTree
## Real game renderer. Cameras/flood setup are staged; physics routes have separate tests.
var game: Node3D
var records := []
var failed := false
func _initialize() -> void: call_deferred("run")
func pose(player: Node3D,eye: Camera3D,at: Vector3,target: Vector3) -> void:
	player.set_physics_process(false)
	player.global_position=at-Vector3.UP*ShorePlayer.CAMERA_EYE_HEIGHT
	eye.global_position=at; eye.look_at(target); eye.fov=69
func run() -> void:
	var out := OS.get_environment("SHORE_R4_OUT")
	if out.is_empty() or DirAccess.dir_exists_absolute(out): quit(2); return
	DirAccess.make_dir_recursive_absolute(out)
	var mode := OS.get_environment("SHORE_R4_MODE")
	seed(711)
	game=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate(); root.add_child(game)
	game._qa_daylight=0.12
	var player: ShorePlayer=game.get_node("Player")
	var eye: Camera3D=player.get_node("FirstPersonCamera")
	var ocean: ShoreOcean=game.get_node("ShoreWorld/Ocean")
	var basin: Node3D=game.get_node("ShoreWorld/Abyss/DescentRoute/RedTidalBasin")
	var ritual=game.get_node("ShoreRitual")
	player.set_physics_process(false); ritual.set_physics_process(false)
	game.get_node("ChasmProgression").set_process(false)
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	for i in 30: await process_frame
	ocean._clock=12.0
	var a: Vector3=basin.approach[2]; var b: Vector3=basin.approach[3]
	var stairs := a.lerp(b,clampf((-115.0-a.y)/(b.y-a.y),0,1))
	if mode=="performance":
		for v in [["shore",Vector3(-13,0,28),Vector3(-34,-3.8,35)],["boat",Vector3(-65,-2.2,35),Vector3(-140,-3.7,70)],["red-stairs",stairs+Vector3(-4,5,-4),stairs]]:
			pose(player,eye,v[1],v[2])
			for i in 90: await RenderingServer.frame_post_draw
			var times: Array[float]=[]; var draws: Array[int]=[]
			var last := Time.get_ticks_usec()
			for i in 240:
				await RenderingServer.frame_post_draw
				var now := Time.get_ticks_usec(); times.append(float(now-last)/1000.0); last=now
				draws.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			times.sort(); draws.sort()
			records.append({"view":v[0],"p95_ms":times[227],"median_ms":times[119],"draw_calls_median":draws[119],"draw_calls_max":draws[-1],"samples":240,"minimum_60fps":times[227]<=16.667,"stretch_144fps":times[227]<=6.944})
			print("R4_PERF ",records[-1])
	else:
		for frame in 600:
			var t := float(frame)/30.0
			var label := "shore"
			if mode=="ocean":
				if t<6: pose(player,eye,Vector3(-13,0,28),Vector3(-34,-3.8,35))
				elif t<10:
					label="elevated"; pose(player,eye,Vector3(-14,14,28),Vector3(-90,-3.7,60))
				elif t<16:
					label="crossing"
					var at := Vector3(-40,0,38); at.y=ocean.surface_height(at)+sin((t-10.0)*PI)*0.6
					pose(player,eye,at,at+Vector3(-8,1.0,3))
				else:
					label="boat"; pose(player,eye,Vector3(-65,-2.2,35),Vector3(-140,-3.7,70))
			else:
				if t<4:
					label="red-stairs"; pose(player,eye,stairs+Vector3(-4,5,-4),stairs)
				elif t<8:
					label="red-crossing"
					var at := stairs+Vector3(-3,0,-3); at.y=ShoreRedSeaState.height(at,ocean._clock)+sin((t-4)*PI)*0.6
					pose(player,eye,at,at+Vector3(4,1,4))
				elif t<16:
					if frame==240: ritual._begin()
					ritual._physics_process(1.0/30.0)
					label="rising-flood"; pose(player,eye,Vector3(55,-99,234),Vector3(40,-114.5+ShoreRedSeaState.rise,225))
				elif t<17:
					if frame==480: game._debug_respawn()
					label="cancelled"; pose(player,eye,stairs+Vector3(-4,5,-4),stairs)
				elif t<19:
					if frame==510: ritual._begin(); ritual._physics_process(14.0)
					label="staged-high-water"; pose(player,eye,Vector3(55,-85,234),Vector3(40,-90.5,225))
				else:
					if frame==570: game._debug_respawn()
					label="reset"; pose(player,eye,stairs+Vector3(-4,5,-4),stairs)
			await RenderingServer.frame_post_draw
			var actual: float=game._post_material.get_shader_parameter("underwater_depth")
			var mismatch := absf(actual-player.camera_water_depth)
			if OS.get_environment("SHORE_R4_REQUIRE_CAMERA_MATCH")=="1" and mismatch>0.0001: failed=true
			var ambience=game.get_node("Ambience")
			var r := {"frame":frame,"seconds":t,"stage":label,"eye":str(eye.global_position),"clock":ocean._clock,"physical_depth":player.camera_water_depth,"post_depth":actual,"mismatch":mismatch,"rise":ShoreRedSeaState.rise,"red":player.camera_red_region,"siren_db":ambience._siren.volume_db,"siren_position":str(ambience._siren.global_position),"shore_db":ambience._surf.volume_db}
			if ocean.has_node("CoastalContacts"): r["spray_events"]=ocean.get_node("CoastalContacts").get("impact_count")
			records.append(r)
			if frame%60==0 or frame in [479,480,509,510,569,570]: root.get_texture().get_image().save_png(out+"/%03d-%s.png"%[frame,label])
	var file := FileAccess.open(out+"/runtime.json",FileAccess.WRITE)
	file.store_string(JSON.stringify({"mode":mode,"source":OS.get_environment("SHORE_CAPTURE_COMMIT"),"renderer":RenderingServer.get_current_rendering_method(),"device":RenderingServer.get_video_adapter_name(),"frames":records,"passed":not failed,"capture":"Staged cameras in actual game. High-water state is explicitly staged; not a full input-driven ritual run."},"  ")); file.close()
	print("R4_RUNTIME_","FAIL" if failed else "PASS"," mode=",mode)
	await game._quit_cleanly(2 if failed else 0)
