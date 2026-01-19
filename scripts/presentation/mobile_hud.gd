extends CanvasLayer
class_name MobileHUD
## Virtual joystick and button logic for touch controls

signal movement_input(direction: Vector2)
signal look_input(delta: Vector2)
signal button_action(action: String, pressed: bool)

@export var joystick_deadzone: float = 0.1
@export var look_sensitivity: float = 5.0

# Left joystick (movement)
@onready var left_joystick_base: Control = $LeftJoystick/Base
@onready var left_joystick_knob: Control = $LeftJoystick/Knob

# Right joystick (camera)
@onready var right_joystick_base: Control = $RightJoystick/Base
@onready var right_joystick_knob: Control = $RightJoystick/Knob

# Buttons
@onready var jump_button: Button = $Buttons/JumpButton
@onready var fire_button: Button = $Buttons/FireButton
@onready var build_button: Button = $Buttons/BuildButton
@onready var interact_button: Button = $Buttons/InteractButton
@onready var place_button: Button = $Buttons/PlaceButton
@onready var next_piece_button: Button = $Buttons/NextPieceButton

# Counters
@onready var ammo_label: Label = $Counters/AmmoLabel
@onready var materials_label: Label = $Counters/MaterialsLabel
@onready var mode_label: Label = $Counters/ModeLabel

var left_touch_index: int = -1
var right_touch_index: int = -1
var left_joystick_center: Vector2 = Vector2.ZERO
var right_joystick_center: Vector2 = Vector2.ZERO


func _ready() -> void:
	# Connect button signals
	jump_button.button_down.connect(_on_jump_pressed)
	jump_button.button_up.connect(_on_jump_released)
	fire_button.button_down.connect(_on_fire_pressed)
	fire_button.button_up.connect(_on_fire_released)
	build_button.pressed.connect(_on_build_pressed)
	interact_button.pressed.connect(_on_interact_pressed)
	place_button.pressed.connect(_on_place_pressed)
	next_piece_button.pressed.connect(_on_next_piece_pressed)

	# Store joystick centers
	left_joystick_center = left_joystick_base.global_position + left_joystick_base.size / 2
	right_joystick_center = right_joystick_base.global_position + right_joystick_base.size / 2

	# Connect to EventBus
	EventBus.ammo_changed.connect(_on_ammo_changed)
	EventBus.materials_changed.connect(_on_materials_changed)
	EventBus.build_mode_entered.connect(_on_build_mode_entered)
	EventBus.build_mode_exited.connect(_on_build_mode_exited)

	# Initialize display
	_update_mode_display(false)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)


func _handle_touch(event: InputEventScreenTouch) -> void:
	var touch_pos: Vector2 = event.position
	var screen_mid: float = get_viewport().get_visible_rect().size.x / 2

	if event.pressed:
		# Determine which joystick based on screen position
		if touch_pos.x < screen_mid and left_touch_index == -1:
			if _is_in_joystick_area(touch_pos, left_joystick_base):
				left_touch_index = event.index
				_update_joystick(left_joystick_knob, left_joystick_base, touch_pos)
		elif touch_pos.x >= screen_mid and right_touch_index == -1:
			if _is_in_joystick_area(touch_pos, right_joystick_base):
				right_touch_index = event.index
				_update_joystick(right_joystick_knob, right_joystick_base, touch_pos)
	else:
		# Release
		if event.index == left_touch_index:
			left_touch_index = -1
			_reset_joystick(left_joystick_knob, left_joystick_base)
			movement_input.emit(Vector2.ZERO)
			EventBus.joystick_input.emit("left", Vector2.ZERO)
		elif event.index == right_touch_index:
			right_touch_index = -1
			_reset_joystick(right_joystick_knob, right_joystick_base)


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == left_touch_index:
		var direction: Vector2 = _update_joystick(left_joystick_knob, left_joystick_base, event.position)
		if direction.length() > joystick_deadzone:
			movement_input.emit(direction)
			EventBus.joystick_input.emit("left", direction)
		else:
			movement_input.emit(Vector2.ZERO)
			EventBus.joystick_input.emit("left", Vector2.ZERO)

	elif event.index == right_touch_index:
		var delta: Vector2 = event.relative * look_sensitivity
		look_input.emit(delta)
		EventBus.joystick_input.emit("right", delta)


func _is_in_joystick_area(pos: Vector2, base: Control) -> bool:
	var rect: Rect2 = Rect2(base.global_position, base.size)
	# Expand the touch area a bit
	rect = rect.grow(40)
	return rect.has_point(pos)


func _update_joystick(knob: Control, base: Control, touch_pos: Vector2) -> Vector2:
	var center: Vector2 = base.global_position + base.size / 2
	var max_distance: float = base.size.x / 2 - knob.size.x / 2

	var offset: Vector2 = touch_pos - center
	if offset.length() > max_distance:
		offset = offset.normalized() * max_distance

	knob.global_position = center + offset - knob.size / 2

	return offset / max_distance


func _reset_joystick(knob: Control, base: Control) -> void:
	var center: Vector2 = base.global_position + base.size / 2
	knob.global_position = center - knob.size / 2


# Button handlers
func _on_jump_pressed() -> void:
	button_action.emit("jump", true)
	EventBus.button_pressed.emit("jump")


func _on_jump_released() -> void:
	button_action.emit("jump", false)
	EventBus.button_released.emit("jump")


func _on_fire_pressed() -> void:
	button_action.emit("fire", true)
	EventBus.button_pressed.emit("fire")


func _on_fire_released() -> void:
	button_action.emit("fire", false)
	EventBus.button_released.emit("fire")


func _on_build_pressed() -> void:
	button_action.emit("build_toggle", true)
	EventBus.button_pressed.emit("build_toggle")


func _on_interact_pressed() -> void:
	button_action.emit("interact", true)
	EventBus.button_pressed.emit("interact")


func _on_place_pressed() -> void:
	button_action.emit("place_build", true)
	EventBus.button_pressed.emit("place_build")


func _on_next_piece_pressed() -> void:
	button_action.emit("next_piece", true)
	EventBus.button_pressed.emit("next_piece")


# HUD updates
func _on_ammo_changed(player_id: int, weapon_id: String, current: int, max_ammo: int) -> void:
	ammo_label.text = "Ammo: %d/%d" % [current, max_ammo]


func _on_materials_changed(player_id: int, wood: int, stone: int, metal: int) -> void:
	materials_label.text = "Wood: %d | Stone: %d | Metal: %d" % [wood, stone, metal]


func _on_build_mode_entered(player_id: int) -> void:
	_update_mode_display(true)


func _on_build_mode_exited(player_id: int) -> void:
	_update_mode_display(false)


func _update_mode_display(build_mode: bool) -> void:
	if build_mode:
		mode_label.text = "BUILD MODE"
		place_button.visible = true
		next_piece_button.visible = true
		fire_button.visible = false
	else:
		mode_label.text = "COMBAT MODE"
		place_button.visible = false
		next_piece_button.visible = false
		fire_button.visible = true
