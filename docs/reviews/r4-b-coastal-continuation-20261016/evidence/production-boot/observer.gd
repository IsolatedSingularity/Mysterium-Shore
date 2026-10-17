extends "res://tests/integration/r4b_startup_observer.gd"
func _ready() -> void:
 super._ready()
 print("R4B_OUTPUT_ROUTING ",JSON.stringify({"driver":AudioServer.get_driver_name(),"device":AudioServer.output_device,"available_devices":AudioServer.get_output_device_list(),"mix_rate":AudioServer.get_mix_rate()}))
