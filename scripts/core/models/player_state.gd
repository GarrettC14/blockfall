class_name PlayerState
extends RefCounted
## Immutable player state data

enum MovementState { DROP, GROUND, DEAD }
enum ActionState { IDLE, FIRING, BUILDING, INTERACTING }

var player_id: int = 0
var position: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
var rotation_y: float = 0.0  # Yaw in radians
var camera_pitch: float = 0.0  # Pitch in radians

var movement_state: MovementState = MovementState.DROP
var action_state: ActionState = ActionState.IDLE

var health: float = 100.0
var max_health: float = 100.0
var shield: float = 0.0
var max_shield: float = 100.0

var is_grounded: bool = false
var is_jumping: bool = false


static func create(id: int, spawn_position: Vector3) -> PlayerState:
	var state: PlayerState = PlayerState.new()
	state.player_id = id
	state.position = spawn_position
	state.movement_state = MovementState.DROP
	return state


func duplicate_state() -> PlayerState:
	var copy: PlayerState = PlayerState.new()
	copy.player_id = player_id
	copy.position = position
	copy.velocity = velocity
	copy.rotation_y = rotation_y
	copy.camera_pitch = camera_pitch
	copy.movement_state = movement_state
	copy.action_state = action_state
	copy.health = health
	copy.max_health = max_health
	copy.shield = shield
	copy.max_shield = max_shield
	copy.is_grounded = is_grounded
	copy.is_jumping = is_jumping
	return copy


func is_alive() -> bool:
	return health > 0.0


func get_look_direction() -> Vector3:
	var direction: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, rotation_y)
	direction = direction.rotated(Vector3.RIGHT.rotated(Vector3.UP, rotation_y), camera_pitch)
	return direction.normalized()


func to_dictionary() -> Dictionary:
	return {
		"player_id": player_id,
		"position": position,
		"velocity": velocity,
		"rotation_y": rotation_y,
		"camera_pitch": camera_pitch,
		"movement_state": movement_state,
		"action_state": action_state,
		"health": health,
		"shield": shield,
		"is_grounded": is_grounded,
	}
