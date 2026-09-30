extends SceneTree

## Runtime identity, not a substitute for route or graphical acceptance.
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var version := Engine.get_version_info()
	var world := World3D.new()
	var implementation := PhysicsServer3D.space_get_direct_state(world.space).get_class()
	var backend: String = ProjectSettings.get_setting_with_override("physics/3d/physics_engine")
	var renderer: String = ProjectSettings.get_setting_with_override("rendering/renderer/rendering_method")
	var interpolation := bool(ProjectSettings.get_setting_with_override("physics/common/physics_interpolation"))
	var separate_thread := bool(ProjectSettings.get_setting_with_override("physics/3d/run_on_separate_thread"))
	var valid: bool = version.major == 4 and version.minor == 7 and version.patch == 1 and version.status == "stable"
	valid = valid and backend == "Jolt Physics" and implementation == "JoltPhysicsDirectSpaceState3D"
	valid = valid and renderer == "gl_compatibility"
	valid = valid and Engine.physics_ticks_per_second == 60
	valid = valid and not interpolation and not separate_thread
	print("RUNTIME_BASELINE_%s version=%s hash=%s configured=%s effective=%s renderer=%s ticks=%d interpolation=%s separate_thread=%s" % [
		"PASS" if valid else "FAIL", version.string, version.hash, backend, implementation, renderer, Engine.physics_ticks_per_second, interpolation, separate_thread])
	world = null
	quit(0 if valid else 2)
