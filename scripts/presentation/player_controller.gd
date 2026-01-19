extends Node
class_name PlayerController
## Translates input (touch/keyboard) into PlayerCommand

@export var player_view: PlayerView
@export var mobile_hud: MobileHUD

var player_id: int = 0
var current_command: PlayerCommand

# Touch input state
var touch_move_direction: Vector2 = Vector2.ZERO
var touch_look_delta: Vector2 = Vector2.ZERO
var touch_jump: bool = false
var touch_fire: bool = false
var touch_build_toggle: bool = false
var touch_place_build: bool = false
var touch_next_piece: bool = false
var touch_interact: bool = false

# Mouse look (for desktop testing)
var mouse_captured: bool = false
var mouse_sensitivity: float = 0.002


func _ready() -> void:
	if mobile_hud:
		mobile_hud.movement_input.connect(_on_movement_input)
		mobile_hud.look_input.connect(_on_look_input)
		mobile_hud.button_action.connect(_on_button_action)

	# Capture mouse for desktop testing
	if not _is_touch_device():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		mouse_captured = true


func _input(event: InputEvent) -> void:
	# Desktop mouse look
	if mouse_captured and event is InputEventMouseMotion:
		touch_look_delta = event.relative

	# Toggle mouse capture with Escape
	if event.is_action_pressed("pause"):
		if mouse_captured:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			mouse_captured = false
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			mouse_captured = true


func _physics_process(_delta: float) -> void:
	# Build command from all input sources
	current_command = _build_command()

	# Apply look input to player view
	if player_view and current_command.has_look():
		player_view.apply_look_input(current_command.look_delta.x, current_command.look_delta.y)

	# Clear one-shot inputs
	_clear_one_shot_inputs()


func _build_command() -> PlayerCommand:
	var cmd: PlayerCommand = PlayerCommand.create(player_id)

	# Combine keyboard and touch movement
	var keyboard_dir: Vector2 = Vector2(
		Input.get_axis("move_left", "move_right"),
		Input.get_axis("move_back", "move_forward")
	)

	# Touch overrides keyboard if active
	if touch_move_direction.length_squared() > 0.01:
		cmd.move_direction = touch_move_direction
	else:
		cmd.move_direction = keyboard_dir

	# Look input
	cmd.look_delta = touch_look_delta

	# Action inputs - combine keyboard and touch
	cmd.jump_pressed = Input.is_action_just_pressed("jump") or touch_jump
	cmd.fire_pressed = Input.is_action_just_pressed("fire") or touch_fire
	cmd.fire_held = Input.is_action_pressed("fire") or touch_fire
	cmd.aim_pressed = Input.is_action_just_pressed("aim")
	cmd.aim_held = Input.is_action_pressed("aim")

	cmd.build_toggle_pressed = Input.is_action_just_pressed("build_toggle") or touch_build_toggle
	cmd.place_build_pressed = Input.is_action_just_pressed("place_build") or touch_place_build
	cmd.next_piece_pressed = Input.is_action_just_pressed("next_piece") or touch_next_piece
	cmd.prev_piece_pressed = Input.is_action_just_pressed("prev_piece")

	cmd.interact_pressed = Input.is_action_just_pressed("interact") or touch_interact
	cmd.pause_pressed = Input.is_action_just_pressed("pause")

	return cmd


func _clear_one_shot_inputs() -> void:
	touch_look_delta = Vector2.ZERO
	touch_jump = false
	touch_fire = false
	touch_build_toggle = false
	touch_place_build = false
	touch_next_piece = false
	touch_interact = false


func _on_movement_input(direction: Vector2) -> void:
	touch_move_direction = direction


func _on_look_input(delta: Vector2) -> void:
	touch_look_delta = delta


func _on_button_action(action: String, pressed: bool) -> void:
	if not pressed:
		return

	match action:
		"jump":
			touch_jump = true
		"fire":
			touch_fire = true
		"build_toggle":
			touch_build_toggle = true
		"place_build":
			touch_place_build = true
		"next_piece":
			touch_next_piece = true
		"interact":
			touch_interact = true


func _is_touch_device() -> bool:
	return OS.has_feature("mobile") or OS.has_feature("web")


func get_current_command() -> PlayerCommand:
	return current_command
