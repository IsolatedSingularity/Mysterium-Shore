extends Node

## Session-local signals and water tension. The composition root supplies peers.
const HOWL_BUILD_SECONDS := 8.0
var _player: ShorePlayer
var _ocean: ShoreOcean
var _howl: AudioStreamPlayer
var _pickup: AudioStreamPlayer
var _prompt: Label
var _inventory: Label
var _flash: ColorRect
var _water_seconds := 0.0
var _water_gain := 0.0
var _notice_seconds := 0.0
var _target := ""
var _collected: Array[String] = []

func configure(player: ShorePlayer,ocean: ShoreOcean) -> void:
	name = "ShoreExploration"
	_player=player
	_ocean=ocean
	_howl=AudioStreamPlayer.new()
	_howl.name="WaterCreature"
	var sample := (ShoreResourceCatalog.get_resource("res://assets/audio/abyss/water_belches.wav") as AudioStreamWAV).duplicate() as AudioStreamWAV
	sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sample.loop_end=sample.data.size()/(4 if sample.stereo else 2)
	_howl.stream=sample
	_howl.bus="Hollow"
	_howl.volume_db=-80
	add_child(_howl)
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
	_inventory=Label.new()
	_inventory.position=Vector2(16,12)
	_inventory.add_theme_font_size_override("font_size",11)
	_inventory.modulate=Color("bdcaca")
	canvas.add_child(_inventory)

func _physics_process(delta: float) -> void:
	if _player==null: return
	_update_water_sound(delta)
	_notice_seconds=maxf(0,_notice_seconds-delta)
	_target=""
	var nearest := 2.5
	var eye := _player.get_node("FirstPersonCamera") as Camera3D
	for id in _ocean.signals:
		var item: Dictionary = _ocean.signals[id]
		if item.collected: continue
		var at := (item.node as Node3D).global_position
		var distance_to_item := eye.global_position.distance_to(at)
		if distance_to_item<nearest and (-eye.global_basis.z).dot((at-eye.global_position).normalized())>0.3:
			nearest=distance_to_item
			_target=id
	if _notice_seconds<=0:
		_prompt.modulate=Color("cadad5")
		_prompt.text="E  Take "+String(_ocean.signals[_target].label) if not _target.is_empty() else ("Hold SPACE to swim" if _player.is_swimming else "")
	if Input.is_action_just_pressed("interact") and not _target.is_empty():
		if _ocean.collect_signal(_target):
			_collected.append(_target)
			_pickup.stream=ShoreResourceCatalog.get_resource("res://assets/audio/maritime/anchor_pickup.wav" if _target=="green" else "res://assets/audio/maritime/lens_pickup.wav") as AudioStream
			_pickup.pitch_scale=1.0
			_pickup.play()
			_prompt.text=String(_ocean.signals[_target].label)+" acquired"
			_prompt.modulate=_ocean.signals[_target].color
			_notice_seconds=2.2
			_inventory.text="SIGNALS  "+str(_collected.size())
			_flash.color=Color(_ocean.signals[_target].color,0.12)
			create_tween().tween_property(_flash,"color:a",0.0,0.55)

func _update_water_sound(delta: float) -> void:
	if _player.is_in_water:
		_water_seconds=minf(HOWL_BUILD_SECONDS,_water_seconds+delta)
		_water_gain=move_toward(_water_gain,1.0,delta*3.0)
		if not _howl.playing: _howl.play()
	else:
		_water_seconds=0.0
		_water_gain=move_toward(_water_gain,0.0,delta*6.0)
		if _water_gain<=0.0: _howl.stop()
	var build := smoothstep(0,HOWL_BUILD_SECONDS,_water_seconds)
	_howl.volume_db=lerpf(-30.0,-10.0,build)+linear_to_db(maxf(0.0001,_water_gain))
