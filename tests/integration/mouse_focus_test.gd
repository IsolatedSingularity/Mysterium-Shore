extends SceneTree
## Real native-window focus transitions; no gameplay/input refactor required.
var failed := false
func _initialize() -> void: call_deferred("run")
func check(ok:bool,message:String) -> void:
	if not ok: failed=true;push_error("MOUSE_FOCUS_FAIL "+message)
func sample(label:String) -> void:
	print("MOUSE_STATE ",label," mode=",Input.mouse_mode," focused=",root.has_focus())
	await create_timer(0.6).timeout
func run() -> void:
	if DisplayServer.get_name()=="headless":quit(2);return
	auto_accept_quit=false
	var game:Node3D=(load("res://scenes/main.tscn") as PackedScene).instantiate();root.add_child(game)
	var player:ShorePlayer=game.get_node("Player")
	player.set_physics_process(false)
	for i in 4:await process_frame
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"scripted launch captured mouse")
	await sample("qa-visible")
	# Exercise the ordinary-play path under a genuine native focus transition.
	player._automated_input=false
	root.grab_focus()
	await create_timer(0.3).timeout
	check(root.has_focus(),"native game window could not obtain focus")
	player._capture_mouse()
	check(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"focused play did not capture")
	await sample("play-captured")
	var other:=Window.new();other.hide();other.force_native=true;other.title="Mouse focus regression check"
	other.size=Vector2i(240,100);root.add_child(other);other.show();other.grab_focus()
	await create_timer(0.3).timeout
	check(not root.has_focus(),"native second window did not take focus")
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"focus loss retained capture")
	player._capture_mouse()
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"background capture request succeeded")
	await sample("focus-lost-visible")
	other.queue_free();await process_frame
	root.grab_focus();await create_timer(0.3).timeout
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"focus return silently recaptured")
	player._capture_mouse()
	check(Input.mouse_mode==Input.MOUSE_MODE_CAPTURED,"play could not recapture")
	root.mode=Window.MODE_MINIMIZED
	await create_timer(0.3).timeout
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"minimized game retained capture")
	await sample("minimized-visible")
	root.mode=Window.MODE_WINDOWED;root.grab_focus();await create_timer(0.3).timeout
	player._capture_mouse()
	# Close handling must release before the delayed audio/world teardown.
	root.close_requested.emit()
	check(Input.mouse_mode==Input.MOUSE_MODE_VISIBLE,"close request retained capture")
	await sample("close-visible")
	print("MOUSE_FOCUS_","FAIL" if failed else "PASS")
	await game._quit_cleanly(2 if failed else 0)
