class_name BuildingSystem
extends RefCounted
## Grid placement, validation, and building logic

const GRID_SIZE := 4.0
const BUILD_RANGE := 10.0
const PREVIEW_UPDATE_RATE := 0.05

var game_simulation: GameSimulation
var inventory_system: InventorySystem

# Available build pieces
var build_pieces: Array[BuildPieceDef] = []

# Player build state: player_id -> BuildState
var build_states: Dictionary = {}


class BuildState:
	var is_building: bool = false
	var selected_piece_index: int = 0
	var preview_position: Vector3 = Vector3.ZERO
	var preview_rotation: float = 0.0
	var preview_valid: bool = false


func _init(simulation: GameSimulation) -> void:
	game_simulation = simulation


func set_inventory_system(system: InventorySystem) -> void:
	inventory_system = system


func register_build_piece(piece: BuildPieceDef) -> void:
	build_pieces.append(piece)


func get_build_state(player_id: int) -> BuildState:
	if not build_states.has(player_id):
		build_states[player_id] = BuildState.new()
	return build_states[player_id]


func toggle_build_mode(player_id: int) -> void:
	var state: BuildState = get_build_state(player_id)
	state.is_building = not state.is_building

	if state.is_building:
		EventBus.build_mode_entered.emit(player_id)
		_emit_piece_selection(player_id, state)
	else:
		EventBus.build_mode_exited.emit(player_id)


func is_building(player_id: int) -> bool:
	var state: BuildState = get_build_state(player_id)
	return state.is_building


func select_next_piece(player_id: int) -> void:
	if build_pieces.is_empty():
		return

	var state: BuildState = get_build_state(player_id)
	state.selected_piece_index = (state.selected_piece_index + 1) % build_pieces.size()
	_emit_piece_selection(player_id, state)


func select_prev_piece(player_id: int) -> void:
	if build_pieces.is_empty():
		return

	var state: BuildState = get_build_state(player_id)
	state.selected_piece_index = (state.selected_piece_index - 1 + build_pieces.size()) % build_pieces.size()
	_emit_piece_selection(player_id, state)


func get_selected_piece(player_id: int) -> BuildPieceDef:
	var state: BuildState = get_build_state(player_id)
	if state.selected_piece_index >= 0 and state.selected_piece_index < build_pieces.size():
		return build_pieces[state.selected_piece_index]
	return null


func rotate_preview(player_id: int, clockwise: bool = true) -> void:
	var state: BuildState = get_build_state(player_id)
	var piece: BuildPieceDef = get_selected_piece(player_id)
	if piece and piece.can_rotate:
		var rotation_delta: float = deg_to_rad(piece.rotation_snap)
		if not clockwise:
			rotation_delta = -rotation_delta
		state.preview_rotation = fmod(state.preview_rotation + rotation_delta, TAU)


func update_preview(player_id: int, look_origin: Vector3, look_direction: Vector3) -> void:
	var state: BuildState = get_build_state(player_id)
	if not state.is_building:
		return

	var piece: BuildPieceDef = get_selected_piece(player_id)
	if not piece:
		return

	# Calculate preview position based on look direction
	var target_pos: Vector3 = look_origin + look_direction * (BUILD_RANGE * 0.5)

	# Snap to grid
	state.preview_position = snap_to_grid(target_pos, piece)

	# Validate placement
	state.preview_valid = validate_placement(player_id, state.preview_position, piece)

	EventBus.build_preview_updated.emit(state.preview_position, state.preview_rotation, state.preview_valid)


func snap_to_grid(position: Vector3, piece: BuildPieceDef) -> Vector3:
	var snapped: Vector3 = Vector3(
		roundf(position.x / GRID_SIZE) * GRID_SIZE,
		roundf(position.y / GRID_SIZE) * GRID_SIZE,
		roundf(position.z / GRID_SIZE) * GRID_SIZE
	)

	# Add piece offset
	snapped += piece.get_build_offset()

	return snapped


func validate_placement(player_id: int, position: Vector3, piece: BuildPieceDef) -> bool:
	# Check player has materials
	if inventory_system:
		if not inventory_system.can_afford_build(player_id, piece.material_type, piece.material_cost):
			return false

	# Check distance from player
	var player_state: PlayerState = game_simulation.get_player_state(player_id)
	if player_state:
		var distance: float = player_state.position.distance_to(position)
		if distance > BUILD_RANGE:
			return false

	# Additional collision checks would go here
	# For MVP, we just allow placement if materials are available

	return true


func try_place(player_id: int, player_state: PlayerState) -> bool:
	var state: BuildState = get_build_state(player_id)
	if not state.is_building:
		return false

	var piece: BuildPieceDef = get_selected_piece(player_id)
	if not piece:
		return false

	if not state.preview_valid:
		return false

	# Consume materials
	if inventory_system:
		if not inventory_system.use_materials(player_id, piece.material_type, piece.material_cost):
			return false

	# Emit build event - presentation layer handles spawning the actual piece
	EventBus.build_piece_placed.emit(
		player_id,
		piece.piece_id,
		state.preview_position,
		state.preview_rotation
	)

	return true


func _emit_piece_selection(player_id: int, state: BuildState) -> void:
	if state.selected_piece_index >= 0 and state.selected_piece_index < build_pieces.size():
		var piece: BuildPieceDef = build_pieces[state.selected_piece_index]
		EventBus.build_piece_selected.emit(player_id, piece.piece_id)
