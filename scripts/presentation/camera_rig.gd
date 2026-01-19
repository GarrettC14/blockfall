extends Node3D
class_name CameraRig
## SpringArm3D third-person camera following player state

@export var follow_speed := 10.0
@export var spring_length := 4.0
@export var spring_margin := 0.2

@onready var yaw_pivot: Node3D = $YawPivot
@onready var pitch_pivot: Node3D = $YawPivot/PitchPivot
@onready var spring_arm: SpringArm3D = $YawPivot/PitchPivot/SpringArm3D
@onready var camera: Camera3D = $YawPivot/PitchPivot/SpringArm3D/Camera3D

var target_yaw: float = 0.0
var target_pitch: float = 0.0


func _ready() -> void:
	spring_arm.spring_length = spring_length
	spring_arm.margin = spring_margin
	# Make camera collision work
	spring_arm.add_excluded_object(get_parent())


func sync_with_state(state: PlayerState) -> void:
	target_yaw = state.rotation_y
	target_pitch = state.camera_pitch


func _process(delta: float) -> void:
	# Smooth rotation
	yaw_pivot.rotation.y = lerp_angle(yaw_pivot.rotation.y, target_yaw, delta * follow_speed)
	pitch_pivot.rotation.x = lerpf(pitch_pivot.rotation.x, target_pitch, delta * follow_speed)


func get_camera() -> Camera3D:
	return camera


func get_look_direction() -> Vector3:
	return -camera.global_transform.basis.z


func get_right_direction() -> Vector3:
	return camera.global_transform.basis.x
