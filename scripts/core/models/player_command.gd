class_name PlayerCommand
extends RefCounted
## Input command struct - captures player intent for a frame

var player_id: int = 0
var timestamp: float = 0.0

# Movement input (normalized -1 to 1)
var move_direction: Vector2 = Vector2.ZERO  # x = strafe, y = forward/back
var look_delta: Vector2 = Vector2.ZERO  # x = yaw, y = pitch

# Action inputs
var jump_pressed: bool = false
var fire_pressed: bool = false
var fire_held: bool = false
var aim_pressed: bool = false
var aim_held: bool = false

var build_toggle_pressed: bool = false
var place_build_pressed: bool = false
var next_piece_pressed: bool = false
var prev_piece_pressed: bool = false

var interact_pressed: bool = false
var pause_pressed: bool = false


static func create(id: int) -> PlayerCommand:
	var cmd: PlayerCommand = PlayerCommand.new()
	cmd.player_id = id
	cmd.timestamp = Time.get_ticks_msec() / 1000.0
	return cmd


static func from_input(id: int) -> PlayerCommand:
	var cmd: PlayerCommand = create(id)

	# Gather movement from input map
	cmd.move_direction = Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_back", "move_forward")
	)

	# Action inputs
	cmd.jump_pressed = Input.is_action_just_pressed("jump")
	cmd.fire_pressed = Input.is_action_just_pressed("fire")
	cmd.fire_held = Input.is_action_pressed("fire")
	cmd.aim_pressed = Input.is_action_just_pressed("aim")
	cmd.aim_held = Input.is_action_pressed("aim")

	cmd.build_toggle_pressed = Input.is_action_just_pressed("build_toggle")
	cmd.place_build_pressed = Input.is_action_just_pressed("place_build")
	cmd.next_piece_pressed = Input.is_action_just_pressed("next_piece")
	cmd.prev_piece_pressed = Input.is_action_just_pressed("prev_piece")

	cmd.interact_pressed = Input.is_action_just_pressed("interact")
	cmd.pause_pressed = Input.is_action_just_pressed("pause")

	return cmd


func has_movement() -> bool:
	return move_direction.length_squared() > 0.01


func has_look() -> bool:
	return look_delta.length_squared() > 0.0001


func to_dictionary() -> Dictionary:
	return {
		"player_id": player_id,
		"timestamp": timestamp,
		"move_direction": move_direction,
		"look_delta": look_delta,
		"jump_pressed": jump_pressed,
		"fire_pressed": fire_pressed,
		"fire_held": fire_held,
	}
