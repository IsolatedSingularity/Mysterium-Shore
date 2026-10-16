extends SceneTree
func _initialize() -> void:
 seed(923541);var expected:=randf();seed(923541)
 var particle:=GPUParticles3D.new()
 print("RNG_PROBE construction_preserves=",randf()==expected)
 seed(923541);expected=randf();seed(923541)
 var copy=particle.duplicate(0)
 print("RNG_PROBE duplicate_preserves=",randf()==expected)
 copy.free();particle.free();quit()
