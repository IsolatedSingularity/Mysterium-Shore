extends SceneTree
# Existing package probe, deferred until production startup releases its cover.
func _initialize() -> void: call_deferred("run")
func run() -> void:
 var game = load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
 root.add_child(game)
 while game.get("atmosphere_ready")==false: await process_frame
 await load("res://src/systems/old_b_integrated_probe.gd").start(game)
