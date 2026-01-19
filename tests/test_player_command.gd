extends GutTest
## Unit tests for PlayerCommand

var command: PlayerCommand


func before_each() -> void:
	command = PlayerCommand.create(1)


func test_create_initializes_correctly() -> void:
	assert_eq(command.player_id, 1, "Player ID should be set")
	assert_eq(command.move_direction, Vector2.ZERO, "Move direction should be zero")
	assert_eq(command.look_delta, Vector2.ZERO, "Look delta should be zero")
	assert_false(command.jump_pressed, "Jump should not be pressed")
	assert_false(command.fire_pressed, "Fire should not be pressed")
	assert_gt(command.timestamp, 0.0, "Timestamp should be set")


func test_has_movement_returns_false_when_no_input() -> void:
	command.move_direction = Vector2.ZERO
	assert_false(command.has_movement(), "Should return false with no movement")


func test_has_movement_returns_true_when_moving() -> void:
	command.move_direction = Vector2(1, 0)
	assert_true(command.has_movement(), "Should return true with movement")


func test_has_movement_returns_false_for_tiny_input() -> void:
	command.move_direction = Vector2(0.001, 0.001)
	assert_false(command.has_movement(), "Should return false for very small movement")


func test_has_look_returns_false_when_no_input() -> void:
	command.look_delta = Vector2.ZERO
	assert_false(command.has_look(), "Should return false with no look input")


func test_has_look_returns_true_when_looking() -> void:
	command.look_delta = Vector2(0.1, 0.1)
	assert_true(command.has_look(), "Should return true with look input")


func test_has_look_returns_false_for_tiny_input() -> void:
	command.look_delta = Vector2(0.0001, 0.0001)
	assert_false(command.has_look(), "Should return false for very small look input")


func test_to_dictionary_contains_essential_fields() -> void:
	command.move_direction = Vector2(0.5, -0.5)
	command.jump_pressed = true
	command.fire_pressed = true

	var dict: Dictionary = command.to_dictionary()

	assert_eq(dict.player_id, 1, "Dictionary should contain player_id")
	assert_eq(dict.move_direction, Vector2(0.5, -0.5), "Dictionary should contain move_direction")
	assert_true(dict.jump_pressed, "Dictionary should contain jump_pressed")
	assert_true(dict.fire_pressed, "Dictionary should contain fire_pressed")
