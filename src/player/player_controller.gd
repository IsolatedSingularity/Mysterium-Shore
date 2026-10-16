class_name ShorePlayer
extends CharacterBody3D

## First-person kinematic character controller tuned for atmospheric pacing.
## Features kinematic inertia, smoothed head bobbing, surface-specific recorded footsteps,
## and unified InputMap actions with physical keycode fallback.

signal debug_respawn_requested
signal debug_chasm_requested

const WALK_SPEED: float = 4.15
const SPRINT_SPEED: float = 6.20
const MOUSE_SENSITIVITY: float = 0.0022
const GRAVITY: float = 20.0
const ACCELERATION: float = 16.0
const PITCH_LIMIT: float = 1.44
const CAMERA_EYE_HEIGHT: float = 0.64
const RESPAWN_FALL_Y: float = -305.0

var _camera_pitch: float = -0.04
var _bob_phase: float = 0.0
var _spawn_position: Vector3 = Vector3.ZERO
var _step_cooldown: float = 0.0
var _abyss_influence: float = 0.0
var _environment_clock: float = 0.0
var _ocean: ShoreOcean
var underwater_depth := 0.0
# Optical classification belongs to the final rendered eye, not body contact.
# The original filtered depth remains available to the existing ocean/audio path.
var camera_water_depth := 0.0
var camera_waterline := 0.0
var camera_red_region := false
var camera_in_red_water := false
var camera_immersion := 0.0
var attention_pulse := 0.0
var _attention_armed := true
var is_in_water := false
var is_swimming := false
var is_in_red_water := false
var ritual_shake := 0.0
var forced_upflow := 0.0
var wet_seconds := 0.0

var _camera: Camera3D
var _footstep_player: AudioStreamPlayer
var _surface_steps: RefCounted
var _last_surface := "gravel"
var _automated_input := false

func _ready() -> void:
	_spawn_position = global_position
	_ocean = get_parent().get_node("ShoreWorld/Ocean") as ShoreOcean
	for action in {"swim":KEY_SPACE,"interact":KEY_E}:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var key := InputEventKey.new()
			key.physical_keycode={"swim":KEY_SPACE,"interact":KEY_E}[action]
			InputMap.action_add_event(action,key)
	# Keep the capsule glued to the continuous road bed across generated
	# ribbon seams. The small margin prevents mesh-edge snagging while keeping
	# ordinary prop collisions intact.
	floor_snap_length = 0.38
	floor_max_angle = deg_to_rad(52.0)
	floor_stop_on_slope = true
	safe_margin = 0.02
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	_setup_collision_body()
	_setup_camera()
	_setup_footstep_audio()
	# Scripted/QA launches never need the OS pointer. Ordinary play captures only
	# a focused visible window, and requires a click to resume after focus loss.
	var arguments := OS.get_cmdline_args()+OS.get_cmdline_user_args()
	_automated_input = DisplayServer.get_name()=="headless" or "--script" in arguments or "-s" in arguments
	for argument in arguments:
		if argument.begins_with("--capture") or argument in ["--performance-test","--smoke-test","--test"]:
			_automated_input = true
	get_window().focus_exited.connect(_release_mouse)
	get_window().close_requested.connect(_release_mouse)
	get_window().visibility_changed.connect(_check_mouse_focus)
	_capture_mouse.call_deferred()

func _capture_mouse() -> void:
	if not _automated_input and get_window().has_focus() and get_window().visible and get_window().mode!=Window.MODE_MINIMIZED:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		_release_mouse()

func _release_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _check_mouse_focus() -> void:
	if _automated_input or not get_window().has_focus() or not get_window().visible or get_window().mode==Window.MODE_MINIMIZED:
		_release_mouse()

func _process(_delta: float) -> void:
	# Also handles platform focus/minimize transitions missed by a signal.
	if Input.mouse_mode!=Input.MOUSE_MODE_VISIBLE:
		_check_mouse_focus()

func _exit_tree() -> void:
	_release_mouse()

func _setup_collision_body() -> void:
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.55
	
	var collider := CollisionShape3D.new()
	collider.name = "PlayerCollider"
	collider.shape = capsule
	add_child(collider)

func _setup_camera() -> void:
	_camera = Camera3D.new()
	_camera.name = "FirstPersonCamera"
	_camera.position.y = CAMERA_EYE_HEIGHT
	_camera.fov = 69.0
	_camera.near = 0.16
	_camera.far = 240000.0
	_camera.current = true
	add_child(_camera)

func _setup_footstep_audio() -> void:
	_footstep_player = AudioStreamPlayer.new()
	_footstep_player.name = "FootstepAudio"
	_surface_steps=preload("res://src/audio/surface_footsteps.gd").new()
	_footstep_player.stream = _surface_steps.next("gravel")
	_footstep_player.volume_db = -22.0
	add_child(_footstep_player)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and get_window().has_focus():
		var motion := event as InputEventMouseMotion
		rotation.y -= motion.relative.x * MOUSE_SENSITIVITY
		_camera_pitch = clampf(_camera_pitch - motion.relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
		_camera.rotation.x = _camera_pitch
	elif event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_R:
		debug_respawn_requested.emit()
	elif event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_P:
		debug_chasm_requested.emit()
	elif event is InputEventKey and event.is_pressed() and not event.is_echo() and event.keycode == KEY_F11:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif event is InputEventKey and event.is_pressed() and not event.is_echo() and event.keycode == KEY_F8:
		get_window().content_scale_size=Vector2i(640,360) if get_window().content_scale_size.x==480 else Vector2i(480,270)
	elif event.is_action_pressed("toggle_cursor") or (event is InputEventKey and event.is_pressed() and event.keycode == KEY_ESCAPE):
		_release_mouse()
	elif event is InputEventMouseButton and event.is_pressed():
		_capture_mouse()

func _physics_process(delta: float) -> void:
	_environment_clock += delta
	var input_vector := _get_movement_input()
	var move_direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var is_sprinting := Input.is_action_pressed("sprint") or Input.is_physical_key_pressed(KEY_SHIFT)
	var in_red_region := ShoreRedSeaState.contains(global_position)
	var sea_y := ShoreRedSeaState.height(global_position,_ocean._clock) if in_red_region else _ocean.surface_height(global_position)
	var offshore := in_red_region or _ocean.contains_water(global_position)
	is_in_water = offshore and global_position.y-0.72<sea_y
	is_swimming = is_in_water and global_position.y<sea_y+(0.24 if is_swimming else 0.12)
	is_in_red_water = is_in_water and in_red_region
	var stroke := Input.is_action_pressed("swim")
	var target_speed := SPRINT_SPEED if is_sprinting else WALK_SPEED
	if is_swimming: target_speed=3.6 if stroke else 2.45
	elif is_in_water: target_speed*=0.72
	
	var current := Vector3.ZERO
	if is_swimming and not in_red_region:
		# Beyond the launch, a gradual shoreward current contains the swim area
		# well inside the finite ocean mesh, without an invisible offshore wall.
		current.x = smoothstep(95.0,145.0,-global_position.x)*4.8
		current.z = -signf(global_position.z-60.0)*smoothstep(250.0,330.0,absf(global_position.z-60.0))*4.8
		# The storm-broken rear headland also drives a visible coastal return flow.
		current.z+=smoothstep(52.0,78.0,-global_position.z)*6.0
	velocity.x = move_toward(velocity.x, move_direction.x * target_speed+current.x, delta * ACCELERATION)
	velocity.z = move_toward(velocity.z, move_direction.z * target_speed+current.z, delta * ACCELERATION)
	
	if is_swimming:
		# Hold to surface; releasing sinks slowly, even without horizontal input.
		var rise := minf(2.6,(sea_y-0.12-global_position.y)*7.0) if stroke else -0.65
		if stroke and not in_red_region:
			# Track the same moving wave along the swimmer's path. Feedback alone
			# lagged behind the steeper crests; no camera offset or teleport is used.
			var step := maxf(delta,0.001)
			var next_at := global_position+Vector3(velocity.x,0,velocity.z)*step
			var surface_velocity := (ShoreSeaState.height(next_at,_ocean._clock+step,_ocean._wind)-sea_y)/step
			rise=clampf(surface_velocity+(sea_y-0.12-global_position.y)*7.0,-2.6,2.6)
		if in_red_region and forced_upflow>0.0:
			# Feed forward the shared mean-surface velocity; clearance feedback
			# still bounds transport near waves and collision remains authoritative.
			rise=maxf(rise,minf(forced_upflow,ShoreRedSeaState.rise_velocity+(sea_y-0.1-global_position.y)*7.0))
		# Water entry dissipates a long fall before applying swim acceleration.
		var carrier := forced_upflow if in_red_region else 0.0
		velocity.y = move_toward(clampf(velocity.y,-3.0,maxf(3.0,carrier)),rise,delta*(5.5+carrier*0.65))
	elif not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		# Floor snap supplies adhesion. A forced downward velocity can make
		# move_and_slide cancel a slow horizontal start on a level stair landing.
		velocity.y = 5.8 if Input.is_action_just_pressed("swim") else 0.0
		
	move_and_slide()
	var target_depth := maxf(0.0,sea_y-_camera.global_position.y) if is_in_water else 0.0
	underwater_depth=lerpf(underwater_depth,target_depth,1.0-exp(-delta*12.0))
	if underwater_depth<0.005: underwater_depth=0.0
	wet_seconds=12.0 if is_in_water else maxf(0.0,wet_seconds-delta)
	attention_pulse = maxf(0.0,attention_pulse-delta/3.2)
	_update_head_bob(delta, minf(input_vector.length(),get_real_velocity().length()), target_speed)
	
	if global_position.y < RESPAWN_FALL_Y:
		get_parent()._on_abyss_fall(self)

func _get_movement_input() -> Vector2:
	if InputMap.has_action("move_left") and InputMap.has_action("move_right") and InputMap.has_action("move_forward") and InputMap.has_action("move_back"):
		var vec := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if vec.length_squared() > 0.001:
			return vec
			
	var raw := Vector2.ZERO
	raw.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
	raw.y = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	return raw.normalized() if raw.length_squared() > 1.0 else raw

func _update_head_bob(delta: float, input_magnitude: float, current_speed: float) -> void:
	_step_cooldown = maxf(0.0, _step_cooldown - delta)
	var pressure_sway := sin(_environment_clock * 0.67) * 0.0035 * _abyss_influence
	pressure_sway += sin(_environment_clock * 1.13 + 0.8) * 0.0015 * _abyss_influence
	_camera.rotation.z = pressure_sway + sin(_environment_clock*31.0)*0.009*attention_pulse
	_camera.rotation.x = _camera_pitch + sin(_environment_clock*23.7)*0.006*attention_pulse
	# Bounded non-periodic tremor. Mouse control remains live throughout the rise.
	_camera.rotation.x+=(sin(_environment_clock*19.3)+sin(_environment_clock*31.7)*0.4)*0.018*ritual_shake
	_camera.rotation.z+=(sin(_environment_clock*17.1)+sin(_environment_clock*27.3)*0.3)*0.022*ritual_shake
	# Low-frequency pressure follows actual vertical transport, not random shake.
	if is_in_red_water and forced_upflow>0.0:
		_camera.rotation.x-=clampf(velocity.y/6.2,-1.0,1.0)*0.026*ritual_shake
		_camera.rotation.z+=sin(_environment_clock*1.8)*0.012*ritual_shake
	var pressure_lift := sin(_environment_clock * 0.41) * 0.006 * _abyss_influence
	
	if input_magnitude > 0.1 and is_on_floor() and not is_swimming:
		_bob_phase += delta * current_speed * 1.65
		_camera.position.y = CAMERA_EYE_HEIGHT + sin(_bob_phase * 2.0) * 0.018 + pressure_lift
		_camera.position.x = cos(_bob_phase) * 0.012
		
		if _step_cooldown <= 0.0:
			_last_surface=_surface_steps.choose(self)
			_footstep_player.stream=_surface_steps.next("water" if wet_seconds>0.0 and fmod(_bob_phase,3.0)<1.0 else _last_surface)
			_footstep_player.pitch_scale = randf_range(0.94, 1.05)
			_footstep_player.volume_db = randf_range(-18.0, -15.5)
			_footstep_player.bus="ChasmFoley" if global_position.y < -6.0 else "Hollow"
			_footstep_player.play()
			_step_cooldown = 0.48 if current_speed <= WALK_SPEED else 0.34
	else:
		_camera.position = _camera.position.lerp(Vector3(0.0, CAMERA_EYE_HEIGHT + pressure_lift, 0.0), delta * 7.0)


func set_abyss_influence(influence: float) -> void:
	_abyss_influence = clampf(influence, 0.0, 1.0)
	if influence<0.55: _attention_armed=true
	if influence>0.82 and _attention_armed:
		attention_pulse=1.0
		_attention_armed=false
	if _camera != null:
		_camera.fov = 69.0

func update_camera_water_state() -> void:
	# Called at pre-draw after physics, head bob and all water clocks/state.
	var at := _camera.global_position
	camera_red_region=ShoreRedSeaState.contains(at)
	var wet := camera_red_region or _ocean.contains_water(at)
	camera_waterline=ShoreRedSeaState.height(at,_ocean._clock) if camera_red_region else _ocean.surface_height(at)
	camera_water_depth=maxf(0.0,camera_waterline-at.y) if wet else 0.0
	camera_in_red_water=camera_red_region and camera_water_depth>0.0
	# A medium boundary is not a delayed whole-screen color blend. The spatial
	# optical path still tends to zero toward the surface and preserves detail.
	camera_immersion=1.0 if camera_in_red_water else 0.0

func reset_to_spawn() -> void:
	global_position = _spawn_position
	rotation = Vector3(0,PI,0)
	velocity = Vector3.ZERO
	underwater_depth=0.0
	camera_water_depth=0.0; camera_immersion=0.0
	camera_red_region=false; camera_in_red_water=false
	attention_pulse=0.0
	ritual_shake=0.0
	forced_upflow=0.0
	_attention_armed=true
	is_in_water = false
	is_swimming = false
	is_in_red_water = false
	_camera_pitch = -0.04
	_camera.rotation = Vector3(_camera_pitch,0,0)
	_camera.position = Vector3(0,CAMERA_EYE_HEIGHT,0)
	_bob_phase = 0.0
	_step_cooldown = 0.0
