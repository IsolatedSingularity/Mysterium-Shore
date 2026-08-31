class_name ShorePlayer
extends CharacterBody3D

## First-person kinematic character controller tuned for atmospheric pacing.
## Features kinematic inertia, smoothed head bobbing, randomized gravel footsteps,
## and unified InputMap actions with physical keycode fallback.

const WALK_SPEED: float = 4.15
const SPRINT_SPEED: float = 6.20
const MOUSE_SENSITIVITY: float = 0.0022
const GRAVITY: float = 20.0
const ACCELERATION: float = 16.0
const PITCH_LIMIT: float = 1.44
const CAMERA_EYE_HEIGHT: float = 0.64
const RESPAWN_FALL_Y: float = -65.0

var _camera_pitch: float = -0.04
var _bob_phase: float = 0.0
var _spawn_position: Vector3 = Vector3.ZERO
var _step_cooldown: float = 0.0
var _abyss_influence: float = 0.0
var _environment_clock: float = 0.0

var _camera: Camera3D
var _footstep_player: AudioStreamPlayer

func _ready() -> void:
	_spawn_position = global_position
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
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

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
	_camera.far = 1350000.0
	_camera.current = true
	add_child(_camera)

func _setup_footstep_audio() -> void:
	_footstep_player = AudioStreamPlayer.new()
	_footstep_player.name = "FootstepAudio"
	_footstep_player.stream = _generate_gravel_footstep()
	_footstep_player.volume_db = -22.0
	add_child(_footstep_player)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var motion := event as InputEventMouseMotion
		rotation.y -= motion.relative.x * MOUSE_SENSITIVITY
		_camera_pitch = clampf(_camera_pitch - motion.relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
		_camera.rotation.x = _camera_pitch
	elif event.is_action_pressed("toggle_cursor") or (event is InputEventKey and event.is_pressed() and event.keycode == KEY_ESCAPE):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.is_pressed():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	_environment_clock += delta
	var input_vector := _get_movement_input()
	var move_direction := (transform.basis * Vector3(input_vector.x, 0.0, input_vector.y)).normalized()
	var is_sprinting := Input.is_action_pressed("sprint") or Input.is_physical_key_pressed(KEY_SHIFT)
	var target_speed := SPRINT_SPEED if is_sprinting else WALK_SPEED
	
	velocity.x = move_toward(velocity.x, move_direction.x * target_speed, delta * ACCELERATION)
	velocity.z = move_toward(velocity.z, move_direction.z * target_speed, delta * ACCELERATION)
	
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = -0.25
		
	move_and_slide()
	_update_head_bob(delta, input_vector.length(), target_speed)
	
	if global_position.y < RESPAWN_FALL_Y:
		global_position = _spawn_position
		velocity = Vector3.ZERO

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
	_camera.rotation.z = pressure_sway
	var pressure_lift := sin(_environment_clock * 0.41) * 0.006 * _abyss_influence
	
	if input_magnitude > 0.1 and is_on_floor():
		_bob_phase += delta * current_speed * 1.65
		_camera.position.y = CAMERA_EYE_HEIGHT + sin(_bob_phase * 2.0) * 0.018 + pressure_lift
		_camera.position.x = cos(_bob_phase) * 0.012
		
		if _step_cooldown <= 0.0:
			_footstep_player.pitch_scale = randf_range(0.84, 1.06)
			_footstep_player.volume_db = randf_range(-23.5, -20.8)
			_footstep_player.play()
			_step_cooldown = 0.48 if current_speed <= WALK_SPEED else 0.34
	else:
		_camera.position = _camera.position.lerp(Vector3(0.0, CAMERA_EYE_HEIGHT + pressure_lift, 0.0), delta * 7.0)


func set_abyss_influence(influence: float) -> void:
	_abyss_influence = clampf(influence, 0.0, 1.0)
	if _camera != null:
		_camera.fov = lerpf(69.0, 32.0, smoothstep(0.72, 1.0, _abyss_influence))

func _generate_gravel_footstep() -> AudioStreamWAV:
	var sample_count := 2100
	var byte_data := PackedByteArray()
	byte_data.resize(sample_count * 2)
	
	var rng := RandomNumberGenerator.new()
	rng.seed = 87541
	
	for i in sample_count:
		var t := float(i) / 22050.0
		var envelope := exp(-t * 48.0)
		var bass_thud := sin(t * TAU * 74.0) * 0.48
		var gravel_grit := rng.randf_range(-1.0, 1.0) * 0.30
		var sample_val := clampf((bass_thud + gravel_grit) * envelope, -1.0, 1.0)
		byte_data.encode_s16(i * 2, int(sample_val * 32767.0))
		
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.stereo = false
	stream.data = byte_data
	return stream
