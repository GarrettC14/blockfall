extends CharacterBody3D
class_name PlayerView
## CharacterBody3D that syncs visuals with PlayerState

@export var player_id: int = 0

@onready var collision_shape: CollisionShape3D = $CollisionShape3D
@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var camera_rig: CameraRig = $CameraRig
@onready var interact_ray: RayCast3D = $InteractRay
@onready var weapon_mount: Node3D = $WeaponMount

var game_simulation: GameSimulation
var current_command: PlayerCommand


func _ready() -> void:
	game_simulation = GameSimulation.new()
	GameManager.game_simulation = game_simulation
	GameManager.movement_system = game_simulation.movement_system

	# Spawn player
	game_simulation.spawn_player(player_id, global_position)


func _physics_process(delta: float) -> void:
	if not GameManager.is_playing():
		return

	# Gather input
	current_command = PlayerCommand.from_input(player_id)

	# Process through simulation
	var state: PlayerState = game_simulation.process_command(current_command, delta, is_on_floor())

	if state:
		# Apply velocity from state
		velocity = state.velocity

		# Move the CharacterBody3D
		move_and_slide()

		# Update state position after physics
		state.position = global_position

		# Sync camera
		camera_rig.sync_with_state(state)

		# Update interact ray direction
		interact_ray.target_position = camera_rig.get_look_direction() * 5.0


func apply_look_input(delta_x: float, delta_y: float) -> void:
	if current_command:
		current_command.look_delta = Vector2(delta_x, delta_y)


func get_current_state() -> PlayerState:
	return game_simulation.get_player_state(player_id)


func get_camera() -> Camera3D:
	return camera_rig.get_camera()


func get_look_direction() -> Vector3:
	return camera_rig.get_look_direction()
