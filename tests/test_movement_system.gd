extends GutTest
## Unit tests for MovementSystem

var movement_system: MovementSystem
var player_state: PlayerState
var command: PlayerCommand


func before_each() -> void:
	movement_system = MovementSystem.new()
	player_state = PlayerState.create(1, Vector3(0, 100, 0))
	command = PlayerCommand.create(1)


func test_drop_state_applies_gravity() -> void:
	player_state.movement_state = PlayerState.MovementState.DROP
	player_state.velocity = Vector3.ZERO

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, false)

	assert_lt(new_state.velocity.y, 0.0, "Velocity should be negative (falling)")


func test_drop_state_respects_terminal_velocity() -> void:
	player_state.movement_state = PlayerState.MovementState.DROP
	player_state.velocity = Vector3(0, -100, 0)  # Already exceeding terminal

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, false)

	assert_gte(new_state.velocity.y, -MovementSystem.DROP_TERMINAL_VELOCITY,
		"Velocity should not exceed terminal velocity")


func test_drop_state_transitions_to_ground_on_landing() -> void:
	player_state.movement_state = PlayerState.MovementState.DROP
	player_state.velocity = Vector3(0, -10, 0)

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, true)  # is_on_floor = true

	assert_eq(new_state.movement_state, PlayerState.MovementState.GROUND,
		"Should transition to GROUND state on landing")


func test_ground_state_allows_walking() -> void:
	player_state.movement_state = PlayerState.MovementState.GROUND
	player_state.velocity = Vector3.ZERO
	command.move_direction = Vector2(0, 1)  # Forward

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, true)

	assert_ne(new_state.velocity, Vector3.ZERO, "Should have velocity when moving")


func test_ground_state_allows_jumping() -> void:
	player_state.movement_state = PlayerState.MovementState.GROUND
	player_state.velocity = Vector3.ZERO
	command.jump_pressed = true

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, true)

	assert_eq(new_state.velocity.y, MovementSystem.JUMP_VELOCITY,
		"Should have jump velocity when jumping")
	assert_true(new_state.is_jumping, "Should be marked as jumping")


func test_cannot_jump_while_in_air() -> void:
	player_state.movement_state = PlayerState.MovementState.GROUND
	player_state.velocity = Vector3(0, 5, 0)  # Already in air
	command.jump_pressed = true

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, false)  # Not on floor

	assert_ne(new_state.velocity.y, MovementSystem.JUMP_VELOCITY,
		"Should not jump when not on floor")


func test_look_input_updates_rotation() -> void:
	player_state.rotation_y = 0.0
	player_state.camera_pitch = 0.0
	command.look_delta = Vector2(100, 50)  # Look right and down

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, true)

	assert_ne(new_state.rotation_y, 0.0, "Yaw should change with look input")
	assert_ne(new_state.camera_pitch, 0.0, "Pitch should change with look input")


func test_camera_pitch_is_clamped() -> void:
	player_state.camera_pitch = 0.0
	command.look_delta = Vector2(0, 10000)  # Look way down

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, true)

	assert_lte(new_state.camera_pitch, MovementSystem.CAMERA_PITCH_MAX,
		"Pitch should be clamped to max")
	assert_gte(new_state.camera_pitch, MovementSystem.CAMERA_PITCH_MIN,
		"Pitch should be clamped to min")


func test_dead_state_has_zero_velocity() -> void:
	player_state.movement_state = PlayerState.MovementState.DEAD
	player_state.velocity = Vector3(10, 10, 10)
	command.move_direction = Vector2(1, 1)

	var new_state: PlayerState = movement_system.process_movement(player_state, command, 0.1, true)

	assert_eq(new_state.velocity, Vector3.ZERO, "Dead players should have zero velocity")


func test_can_interact_returns_true_when_grounded_and_alive() -> void:
	player_state.movement_state = PlayerState.MovementState.GROUND
	player_state.health = 100.0

	assert_true(movement_system.can_interact(player_state),
		"Should be able to interact when grounded and alive")


func test_can_interact_returns_false_when_dropping() -> void:
	player_state.movement_state = PlayerState.MovementState.DROP
	player_state.health = 100.0

	assert_false(movement_system.can_interact(player_state),
		"Should not be able to interact while dropping")


func test_can_interact_returns_false_when_dead() -> void:
	player_state.movement_state = PlayerState.MovementState.GROUND
	player_state.health = 0.0

	assert_false(movement_system.can_interact(player_state),
		"Should not be able to interact when dead")
