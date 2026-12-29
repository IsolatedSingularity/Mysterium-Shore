extends RefCounted
## Ambience owns the bounded physical patches. Visual samples no longer place audio.
var _field := preload("res://src/audio/outdoor_rain_patches.gd").new()

func build(director: Node3D) -> void:
	_field.build(director)

func observe(_contacts: Dictionary,_clock: float) -> void:
	# Preserve the existing weather callback without consuming view-selected hits.
	pass

func update(delta: float,state: Dictionary,player: Node3D,score_presence: float) -> void:
	_field.update(delta,state,player,score_presence)

func physics_update(delta: float,state: Dictionary,player: Node3D) -> void:
	_field.physics_update(delta,state,player)

func telemetry() -> Dictionary:
	return _field.telemetry()
