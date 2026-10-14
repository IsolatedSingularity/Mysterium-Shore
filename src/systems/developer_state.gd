extends Node
## Physical L is a one-shot request to the existing scene/ritual coordinators.
var _game: Node3D
var _pending := false

func configure(game: Node3D) -> void:
	_game=game; name="DeveloperState"
	if get_tree().has_meta("developer_aftermath_request"):
		var aftermath: bool=get_tree().get_meta("developer_aftermath_request")
		get_tree().remove_meta("developer_aftermath_request")
		if aftermath: game.get_node("ShoreRitual").developer_complete_at_spawn()
	if "--verify-industrial-toggle" in game._arguments and not get_tree().has_meta("industrial_toggle_running"):
		get_tree().set_meta("industrial_toggle_running",true)
		var probe := preload("res://src/systems/industrial_toggle_probe.gd").new()
		get_tree().root.add_child.call_deferred(probe)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_L:
		if _pending: return
		_pending=true; get_viewport().set_input_as_handled()
		_reload.call_deferred(not _game.get_node("ShoreRitual").completed)

func _reload(aftermath: bool) -> void:
	_game.get_node("ShoreRitual").reset_effects()
	if _game._respawn_tween!=null and _game._respawn_tween.is_valid(): _game._respawn_tween.kill()
	# Bus reverb buffers outlive scenes. Retain settings, discard old-state tails.
	for bus in AudioServer.bus_count:
		for index in AudioServer.get_bus_effect_count(bus):
			var effect := AudioServer.get_bus_effect(bus,index)
			if effect is AudioEffectReverb:
				var enabled := AudioServer.is_bus_effect_enabled(bus,index)
				AudioServer.remove_bus_effect(bus,index)
				AudioServer.add_bus_effect(bus,effect.duplicate(),index)
				AudioServer.set_bus_effect_enabled(bus,index,enabled)
	# Only an argument across reload, not a persistent world-state authority.
	get_tree().set_meta("developer_aftermath_request",aftermath)
	var error := get_tree().reload_current_scene()
	if error!=OK:
		get_tree().remove_meta("developer_aftermath_request"); _pending=false
		push_error("Developer state reload failed: "+error_string(error))

static func collect_arguments() -> Array[String]:
	var result: Array[String] = []
	for argument in OS.get_cmdline_user_args(): result.append(String(argument))
	for argument in OS.get_cmdline_args():
		var value := String(argument)
		if value not in result: result.append(value)
	return result
