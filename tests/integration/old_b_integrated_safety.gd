extends "res://tests/integration/r3_gallery_safety.gd"
func _initialize() -> void:
	preload("res://tests/integration/old_b_integrated_fixture.gd").attach(root)
	super._initialize()
