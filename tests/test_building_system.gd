extends GutTest
## Unit tests for BuildingSystem

var building_system: BuildingSystem
var game_simulation: GameSimulation
var inventory_system: InventorySystem
var wall_piece: BuildPieceDef


func before_each() -> void:
	game_simulation = GameSimulation.new()
	game_simulation.spawn_player(1, Vector3(0, 0, 0))

	building_system = BuildingSystem.new(game_simulation)

	inventory_system = InventorySystem.new(game_simulation)
	inventory_system.create_inventory(1)
	building_system.set_inventory_system(inventory_system)

	wall_piece = BuildPieceDef.new()
	wall_piece.piece_id = "wall"
	wall_piece.piece_type = BuildPieceDef.PieceType.WALL
	wall_piece.material_cost = 10
	wall_piece.material_type = "wood"

	building_system.register_build_piece(wall_piece)


func test_toggle_build_mode_enables_building() -> void:
	building_system.toggle_build_mode(1)

	assert_true(building_system.is_building(1), "Should be in build mode after toggle")


func test_toggle_build_mode_disables_building() -> void:
	building_system.toggle_build_mode(1)  # Enable
	building_system.toggle_build_mode(1)  # Disable

	assert_false(building_system.is_building(1), "Should not be in build mode after second toggle")


func test_get_selected_piece_returns_first_piece() -> void:
	var piece: BuildPieceDef = building_system.get_selected_piece(1)

	assert_eq(piece, wall_piece, "Should return the first registered piece")


func test_select_next_piece_cycles_through_pieces() -> void:
	var floor_piece: BuildPieceDef = BuildPieceDef.new()
	floor_piece.piece_id = "floor"
	building_system.register_build_piece(floor_piece)

	building_system.select_next_piece(1)
	var piece: BuildPieceDef = building_system.get_selected_piece(1)

	assert_eq(piece, floor_piece, "Should select floor piece after next")


func test_select_next_piece_wraps_around() -> void:
	building_system.select_next_piece(1)  # Wraps to first (only one piece)
	var piece: BuildPieceDef = building_system.get_selected_piece(1)

	assert_eq(piece, wall_piece, "Should wrap back to first piece")


func test_select_prev_piece_cycles_backwards() -> void:
	var floor_piece: BuildPieceDef = BuildPieceDef.new()
	floor_piece.piece_id = "floor"
	building_system.register_build_piece(floor_piece)

	building_system.select_prev_piece(1)
	var piece: BuildPieceDef = building_system.get_selected_piece(1)

	assert_eq(piece, floor_piece, "Should select floor piece (wrapped from beginning)")


func test_snap_to_grid_snaps_position() -> void:
	var pos: Vector3 = Vector3(5.2, 7.8, -3.1)

	var snapped: Vector3 = building_system.snap_to_grid(pos, wall_piece)

	# Grid size is 4.0, so 5.2 -> 4, 7.8 -> 8, -3.1 -> -4
	# Plus wall offset (0, 2, 0) for height
	assert_eq(snapped.x, 4.0, "X should snap to grid")
	assert_eq(snapped.z, -4.0, "Z should snap to grid")


func test_validate_placement_fails_without_materials() -> void:
	# Inventory has no materials

	var valid: bool = building_system.validate_placement(1, Vector3(4, 2, 4), wall_piece)

	assert_false(valid, "Should fail validation without materials")


func test_validate_placement_succeeds_with_materials() -> void:
	inventory_system.pickup_materials(1, "wood", 100)

	var valid: bool = building_system.validate_placement(1, Vector3(4, 2, 4), wall_piece)

	assert_true(valid, "Should succeed with enough materials")


func test_validate_placement_fails_beyond_range() -> void:
	inventory_system.pickup_materials(1, "wood", 100)

	# Player is at origin, place piece far away
	var valid: bool = building_system.validate_placement(1, Vector3(100, 2, 100), wall_piece)

	assert_false(valid, "Should fail beyond build range")


func test_rotate_preview_changes_rotation() -> void:
	building_system.toggle_build_mode(1)
	var state: BuildingSystem.BuildState = building_system.get_build_state(1)
	var initial_rotation := state.preview_rotation

	building_system.rotate_preview(1, true)

	assert_ne(state.preview_rotation, initial_rotation,
		"Rotation should change after rotate_preview")


func test_rotate_preview_counter_clockwise() -> void:
	building_system.toggle_build_mode(1)
	building_system.rotate_preview(1, true)  # +90
	building_system.rotate_preview(1, false)  # -90

	var state: BuildingSystem.BuildState = building_system.get_build_state(1)
	assert_almost_eq(state.preview_rotation, 0.0, 0.01,
		"Rotation should return to 0 after rotating both ways")
