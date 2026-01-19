extends GutTest
## Unit tests for GameSimulation

var simulation: GameSimulation


func before_each() -> void:
	simulation = GameSimulation.new()


func test_spawn_player_creates_state() -> void:
	var state: PlayerState = simulation.spawn_player(1, Vector3(0, 100, 0))

	assert_not_null(state, "Should return player state")
	assert_eq(state.player_id, 1, "Player ID should be set")
	assert_eq(state.position, Vector3(0, 100, 0), "Position should be spawn position")


func test_spawn_player_uses_default_height() -> void:
	var state: PlayerState = simulation.spawn_player(1)

	assert_eq(state.position.y, GameSimulation.SPAWN_HEIGHT,
		"Should spawn at default height")


func test_get_player_state_returns_spawned_player() -> void:
	simulation.spawn_player(1, Vector3(10, 20, 30))

	var state: PlayerState = simulation.get_player_state(1)

	assert_not_null(state, "Should return player state")
	assert_eq(state.player_id, 1, "Should return correct player")


func test_get_player_state_returns_null_for_unknown_player() -> void:
	var state: PlayerState = simulation.get_player_state(999)

	assert_null(state, "Should return null for unknown player")


func test_process_command_updates_state() -> void:
	simulation.spawn_player(1, Vector3(0, 10, 0))
	var command: PlayerCommand = PlayerCommand.create(1)
	command.move_direction = Vector2(0, 1)  # Forward

	var new_state: PlayerState = simulation.process_command(command, 0.1, false)

	assert_not_null(new_state, "Should return updated state")


func test_process_command_returns_null_for_unknown_player() -> void:
	var command: PlayerCommand = PlayerCommand.create(999)

	var state: PlayerState = simulation.process_command(command, 0.1, false)

	assert_null(state, "Should return null for unknown player")


func test_apply_damage_reduces_health() -> void:
	simulation.spawn_player(1)

	simulation.apply_damage(1, 30.0, "test")
	var state: PlayerState = simulation.get_player_state(1)

	assert_eq(state.health, 70.0, "Health should be reduced by damage")


func test_apply_damage_damages_shield_first() -> void:
	simulation.spawn_player(1)
	var state: PlayerState = simulation.get_player_state(1)
	state.shield = 50.0  # Add shield

	simulation.apply_damage(1, 30.0, "test")
	state = simulation.get_player_state(1)

	assert_eq(state.shield, 20.0, "Shield should absorb damage first")
	assert_eq(state.health, 100.0, "Health should be unchanged")


func test_apply_damage_overflow_to_health() -> void:
	simulation.spawn_player(1)
	var state: PlayerState = simulation.get_player_state(1)
	state.shield = 20.0

	simulation.apply_damage(1, 50.0, "test")
	state = simulation.get_player_state(1)

	assert_eq(state.shield, 0.0, "Shield should be depleted")
	assert_eq(state.health, 70.0, "Remaining damage should hit health")


func test_apply_damage_kills_player() -> void:
	simulation.spawn_player(1)

	simulation.apply_damage(1, 150.0, "test")
	var state: PlayerState = simulation.get_player_state(1)

	assert_eq(state.health, 0.0, "Health should be zero")
	assert_eq(state.movement_state, PlayerState.MovementState.DEAD,
		"Player should be in DEAD state")


func test_apply_damage_clamps_health_at_zero() -> void:
	simulation.spawn_player(1)

	simulation.apply_damage(1, 200.0, "test")
	var state: PlayerState = simulation.get_player_state(1)

	assert_eq(state.health, 0.0, "Health should not go negative")


func test_apply_damage_ignored_for_dead_player() -> void:
	simulation.spawn_player(1)
	simulation.apply_damage(1, 150.0, "test")  # Kill player

	simulation.apply_damage(1, 50.0, "test")  # Try to damage again
	var state: PlayerState = simulation.get_player_state(1)

	assert_eq(state.health, 0.0, "Health should stay at zero")


func test_pending_events_are_generated() -> void:
	simulation.spawn_player(1)

	var events: Array = simulation.get_pending_events()

	assert_gt(events.size(), 0, "Should have pending events after spawn")


func test_get_pending_events_clears_queue() -> void:
	simulation.spawn_player(1)
	simulation.get_pending_events()

	var events: Array = simulation.get_pending_events()

	assert_eq(events.size(), 0, "Events should be cleared after retrieval")
