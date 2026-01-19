extends GutTest
## Unit tests for PlayerState

var player_state: PlayerState


func before_each() -> void:
	player_state = PlayerState.create(1, Vector3(0, 100, 0))


func test_create_initializes_correctly() -> void:
	assert_eq(player_state.player_id, 1, "Player ID should be set")
	assert_eq(player_state.position, Vector3(0, 100, 0), "Position should be set to spawn position")
	assert_eq(player_state.movement_state, PlayerState.MovementState.DROP, "Should start in DROP state")
	assert_eq(player_state.health, 100.0, "Health should be 100")
	assert_eq(player_state.velocity, Vector3.ZERO, "Velocity should be zero initially")


func test_is_alive_returns_true_when_health_positive() -> void:
	player_state.health = 50.0
	assert_true(player_state.is_alive(), "Should be alive with positive health")


func test_is_alive_returns_false_when_health_zero() -> void:
	player_state.health = 0.0
	assert_false(player_state.is_alive(), "Should not be alive with zero health")


func test_is_alive_returns_false_when_health_negative() -> void:
	player_state.health = -10.0
	assert_false(player_state.is_alive(), "Should not be alive with negative health")


func test_duplicate_state_creates_independent_copy() -> void:
	player_state.position = Vector3(10, 20, 30)
	player_state.health = 75.0

	var copy: PlayerState = player_state.duplicate_state()

	assert_eq(copy.position, Vector3(10, 20, 30), "Copy should have same position")
	assert_eq(copy.health, 75.0, "Copy should have same health")

	# Modify original
	player_state.position = Vector3(100, 200, 300)
	player_state.health = 50.0

	# Copy should be unchanged
	assert_eq(copy.position, Vector3(10, 20, 30), "Copy position should be independent")
	assert_eq(copy.health, 75.0, "Copy health should be independent")


func test_get_look_direction_forward_when_no_rotation() -> void:
	player_state.rotation_y = 0.0
	player_state.camera_pitch = 0.0

	var look: Vector3 = player_state.get_look_direction()

	# With no rotation, should look forward (negative Z in Godot)
	assert_almost_eq(look.z, -1.0, 0.01, "Should look forward (negative Z)")
	assert_almost_eq(look.x, 0.0, 0.01, "Should have no X component")
	assert_almost_eq(look.y, 0.0, 0.01, "Should have no Y component")


func test_to_dictionary_contains_all_fields() -> void:
	player_state.health = 80.0
	player_state.shield = 50.0

	var dict: Dictionary = player_state.to_dictionary()

	assert_eq(dict.player_id, 1, "Dictionary should contain player_id")
	assert_eq(dict.health, 80.0, "Dictionary should contain health")
	assert_eq(dict.shield, 50.0, "Dictionary should contain shield")
	assert_true(dict.has("position"), "Dictionary should contain position")
	assert_true(dict.has("velocity"), "Dictionary should contain velocity")
