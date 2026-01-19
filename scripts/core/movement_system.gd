class_name MovementSystem
extends RefCounted
## DROP/GROUND state machine for player movement (pure logic, no Node dependencies)

const WALK_SPEED := 6.0
const SPRINT_SPEED := 9.0
const JUMP_VELOCITY := 8.0
const GRAVITY := 20.0
const DROP_TERMINAL_VELOCITY := 30.0
const GROUND_TERMINAL_VELOCITY := 50.0

const CAMERA_SENSITIVITY := 0.003
const CAMERA_PITCH_MIN := deg_to_rad(-89.0)
const CAMERA_PITCH_MAX := deg_to_rad(89.0)

const LANDING_VELOCITY_THRESHOLD := -5.0  # Velocity below this triggers landing


func process_movement(state: PlayerState, command: PlayerCommand, delta: float, is_on_floor: bool) -> PlayerState:
	var new_state: PlayerState = state.duplicate_state()

	# Apply look input
	new_state.rotation_y -= command.look_delta.x * CAMERA_SENSITIVITY
	new_state.camera_pitch = clampf(
		new_state.camera_pitch - command.look_delta.y * CAMERA_SENSITIVITY,
		CAMERA_PITCH_MIN,
		CAMERA_PITCH_MAX
	)

	# State machine
	match new_state.movement_state:
		PlayerState.MovementState.DROP:
			new_state = _process_drop_state(new_state, command, delta, is_on_floor)
		PlayerState.MovementState.GROUND:
			new_state = _process_ground_state(new_state, command, delta, is_on_floor)
		PlayerState.MovementState.DEAD:
			new_state.velocity = Vector3.ZERO

	new_state.is_grounded = is_on_floor
	return new_state


func _process_drop_state(state: PlayerState, command: PlayerCommand, delta: float, is_on_floor: bool) -> PlayerState:
	var new_state: PlayerState = state

	# Apply gravity with terminal velocity
	new_state.velocity.y -= GRAVITY * delta
	new_state.velocity.y = maxf(new_state.velocity.y, -DROP_TERMINAL_VELOCITY)

	# Limited air control during drop
	var input_dir: Vector3 = Vector3(command.move_direction.x, 0, -command.move_direction.y)
	if input_dir.length() > 0:
		input_dir = input_dir.normalized().rotated(Vector3.UP, new_state.rotation_y)
		# Reduced control while dropping
		new_state.velocity.x = lerpf(new_state.velocity.x, input_dir.x * WALK_SPEED * 0.3, delta * 2.0)
		new_state.velocity.z = lerpf(new_state.velocity.z, input_dir.z * WALK_SPEED * 0.3, delta * 2.0)

	# Check for landing
	if is_on_floor:
		var old_state: int = new_state.movement_state
		new_state.movement_state = PlayerState.MovementState.GROUND
		new_state.velocity.y = 0.0
		new_state.is_jumping = false
		EventBus.movement_state_changed.emit(new_state.player_id, "GROUND")
		EventBus.player_landed.emit(new_state.player_id)

	return new_state


func _process_ground_state(state: PlayerState, command: PlayerCommand, delta: float, is_on_floor: bool) -> PlayerState:
	var new_state: PlayerState = state

	# Apply gravity
	if not is_on_floor:
		new_state.velocity.y -= GRAVITY * delta
		new_state.velocity.y = maxf(new_state.velocity.y, -GROUND_TERMINAL_VELOCITY)
	else:
		new_state.is_jumping = false

	# Horizontal movement
	var input_dir: Vector3 = Vector3(command.move_direction.x, 0, -command.move_direction.y)
	if input_dir.length() > 0:
		input_dir = input_dir.normalized().rotated(Vector3.UP, new_state.rotation_y)
		var target_velocity: Vector3 = input_dir * WALK_SPEED
		var accel: float = 10.0 if is_on_floor else 3.0
		new_state.velocity.x = lerpf(new_state.velocity.x, target_velocity.x, delta * accel)
		new_state.velocity.z = lerpf(new_state.velocity.z, target_velocity.z, delta * accel)
	else:
		# Decelerate
		var decel: float = 15.0 if is_on_floor else 1.0
		new_state.velocity.x = lerpf(new_state.velocity.x, 0.0, delta * decel)
		new_state.velocity.z = lerpf(new_state.velocity.z, 0.0, delta * decel)

	# Jump
	if command.jump_pressed and is_on_floor:
		new_state.velocity.y = JUMP_VELOCITY
		new_state.is_jumping = true

	return new_state


func can_interact(state: PlayerState) -> bool:
	return state.movement_state == PlayerState.MovementState.GROUND and state.is_alive()
