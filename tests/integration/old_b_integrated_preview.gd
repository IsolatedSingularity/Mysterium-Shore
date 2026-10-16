extends "res://tests/integration/nihei_composition_study.gd"
## Inherit the exact historical camera, state and traversal protocol.
var installed := false
func add_part(p: Dictionary) -> void:
	if OS.get_environment("OLD_B_MODE")=="oldB":super.add_part(p);return
	if installed:return
	installed=true
	var candidate := preload("res://src/world/old_b_integrated.gd").new();abyss.add_child(candidate);candidate.build()
func save(label: String) -> void:
	await super.save(label)
	if "--benchmark" in OS.get_cmdline_user_args() and label in ["forward-0.750","forward-0.810","return-0.940"]:
		for i in 60:await process_frame
		var times := [];var prior := Time.get_ticks_usec()
		for i in 120:
			await process_frame
			var now := Time.get_ticks_usec();times.append((now-prior)/1000.0);prior=now
		write_json(label+"-timing.json",{"mode":OS.get_environment("OLD_B_MODE"),"frame_ms":times,"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"policy":"60 warmup plus 120 wall-clock rendered frames; no screenshot during timing; fixed still state, no fixed FPS. Desktop/VSync dependent, bounded comparison only."})
