extends "res://tests/integration/chasm_water_boundary_test.gd"
func _initialize() -> void:
	preload("res://tests/integration/old_b_integrated_fixture.gd").attach(root)
	super._initialize()
