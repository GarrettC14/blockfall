class_name BuildPieceDef
extends Resource
## Resource class for building piece stats

enum PieceType { WALL, FLOOR, RAMP }

@export var piece_id: String = "wall"
@export var display_name: String = "Wall"
@export var piece_type: PieceType = PieceType.WALL

@export_group("Dimensions")
@export var grid_size: Vector3 = Vector3(4, 4, 0.2)  # Width, Height, Depth
@export var collision_size: Vector3 = Vector3(4, 4, 0.2)

@export_group("Stats")
@export var max_health: float = 150.0
@export var material_type: String = "wood"  # wood, stone, metal
@export var material_cost: int = 10

@export_group("Placement")
@export var snap_to_grid: bool = true
@export var can_rotate: bool = true
@export var rotation_snap: float = 90.0  # Degrees


func get_build_offset() -> Vector3:
	# Offset from grid position to center the piece
	match piece_type:
		PieceType.WALL:
			return Vector3(0, grid_size.y / 2, 0)
		PieceType.FLOOR:
			return Vector3(0, grid_size.z / 2, 0)
		PieceType.RAMP:
			return Vector3(0, grid_size.y / 2, 0)
	return Vector3.ZERO
