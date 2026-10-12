extends Node

## Session-local signals. The composition root supplies peers.
var _player: ShorePlayer
var _ocean: ShoreOcean
var _pickup: AudioStreamPlayer
var _prompt: Label
var _flash: ColorRect
var _notice_seconds := 0.0
var _target := ""
var _collected: Array[String] = []

func configure(player: ShorePlayer,ocean: ShoreOcean) -> void:
	name = "ShoreExploration"
	_player=player
	_ocean=ocean
	_pickup=AudioStreamPlayer.new()
	_pickup.name="SignalPickupChime"
	_pickup.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/anchor_pickup.wav") as AudioStream
	_pickup.bus="Hollow"
	_pickup.volume_db=-12
	add_child(_pickup)
	_build_hud()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer=22
	add_child(layer)
	var canvas := Control.new()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
	layer.add_child(canvas)
	_flash=ColorRect.new()
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_flash.color=Color(0,0,0,0)
	canvas.add_child(_flash)
	_prompt=Label.new()
	_prompt.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_prompt.offset_left=-210; _prompt.offset_right=210
	_prompt.offset_top=-65; _prompt.offset_bottom=-35
	_prompt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_prompt.add_theme_font_size_override("font_size",12)
	_prompt.add_theme_color_override("font_shadow_color",Color.BLACK)
	_prompt.add_theme_constant_override("shadow_offset_y",1)
	canvas.add_child(_prompt)

func _physics_process(delta: float) -> void:
	if _player==null: return
	_notice_seconds=maxf(0,_notice_seconds-delta)
	_target=""
	var nearest := 2.5
	var eye := _player.get_node("FirstPersonCamera") as Camera3D
	for id in _ocean.signals:
		var item: Dictionary = _ocean.signals[id]
		if item.collected: continue
		var at := (item.get("interaction",item.node) as Node3D).global_position
		var distance_to_item := eye.global_position.distance_to(at)
		if distance_to_item<nearest and (-eye.global_basis.z).dot((at-eye.global_position).normalized())>0.3:
			nearest=distance_to_item
			_target=id
	if _notice_seconds<=0:
		_prompt.modulate=Color("cadad5")
		var water_hint := "Hold SPACE to rise   Release to dive" if _player.is_swimming else ""
		if _player.forced_upflow>0.0 and _player.is_swimming:
			water_hint="Blocked above. Swim clear." if _player.is_on_ceiling() else "The tide is lifting you"
		_prompt.text=("E  Release the embedded fork" if _target=="red" else "E  Take "+String(_ocean.signals[_target].label)) if not _target.is_empty() else water_hint
	if Input.is_action_just_pressed("interact") and not _target.is_empty():
		if _ocean.collect_signal(_target):
			_collected.append(_target)
			_pickup.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/anchor_pickup.wav" if _target=="green" else "res://assets/audio/maritime/lens_pickup.wav") as AudioStream
			_pickup.pitch_scale=1.0
			if _target=="red":
				_ocean.get_parent().get_node("Abyss/DescentRoute/RedTidalBasin").awaken()
			else: _pickup.play()
			_prompt.text="The seal gives way" if _target=="red" else String(_ocean.signals[_target].label)+" acquired"
			_prompt.modulate=_ocean.signals[_target].color
			_notice_seconds=2.2
			_flash.color=Color(_ocean.signals[_target].color,0.12)
			create_tween().tween_property(_flash,"color:a",0.0,0.55)
