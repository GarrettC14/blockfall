class_name GameSimulation
extends RefCounted
## Authoritative game logic - processes commands, updates state

const SPAWN_HEIGHT := 100.0

var movement_system: MovementSystem
var weapon_system  # Forward declared, set later
var building_system  # Forward declared, set later
var inventory_system  # Forward declared, set later

var player_states: Dictionary = {}  # player_id -> PlayerState
var pending_events: Array[GameEvent] = []


func _init() -> void:
	movement_system = MovementSystem.new()


func spawn_player(player_id: int, spawn_position: Vector3 = Vector3.ZERO) -> PlayerState:
	if spawn_position == Vector3.ZERO:
		spawn_position = Vector3(0, SPAWN_HEIGHT, 0)

	var state: PlayerState = PlayerState.create(player_id, spawn_position)
	player_states[player_id] = state

	pending_events.append(GameEvent.player_spawned(player_id, spawn_position))
	EventBus.player_spawned.emit(player_id, spawn_position)

	return state


func get_player_state(player_id: int) -> PlayerState:
	return player_states.get(player_id)


func process_command(command: PlayerCommand, delta: float, is_on_floor: bool) -> PlayerState:
	var state: PlayerState = player_states.get(command.player_id)
	if not state:
		return null

	# Process movement
	var new_state: PlayerState = movement_system.process_movement(state, command, delta, is_on_floor)

	# Process weapon input
	if weapon_system and command.fire_pressed:
		weapon_system.try_fire(command.player_id, new_state)

	# Process building input
	if building_system:
		if command.build_toggle_pressed:
			building_system.toggle_build_mode(command.player_id)
		if command.place_build_pressed:
			building_system.try_place(command.player_id, new_state)
		if command.next_piece_pressed:
			building_system.select_next_piece(command.player_id)
		if command.prev_piece_pressed:
			building_system.select_prev_piece(command.player_id)

	# Process interaction
	if inventory_system and command.interact_pressed:
		inventory_system.try_interact(command.player_id, new_state)

	# Store updated state
	player_states[command.player_id] = new_state
	return new_state


func apply_damage(player_id: int, damage: float, source: String) -> void:
	var state: PlayerState = player_states.get(player_id)
	if not state or not state.is_alive():
		return

	var new_state: PlayerState = state.duplicate_state()

	# Damage shield first
	if new_state.shield > 0:
		var shield_damage: float = minf(damage, new_state.shield)
		new_state.shield -= shield_damage
		damage -= shield_damage

	# Remaining damage to health
	new_state.health = maxf(0.0, new_state.health - damage)

	player_states[player_id] = new_state
	pending_events.append(GameEvent.player_damaged(player_id, damage, source))
	EventBus.player_damaged.emit(player_id, damage, source)

	if not new_state.is_alive():
		_handle_player_death(player_id)


func _handle_player_death(player_id: int) -> void:
	var state: PlayerState = player_states.get(player_id)
	if state:
		var new_state: PlayerState = state.duplicate_state()
		new_state.movement_state = PlayerState.MovementState.DEAD
		player_states[player_id] = new_state

		pending_events.append(GameEvent.player_died(player_id))
		EventBus.player_died.emit(player_id)


func get_pending_events() -> Array[GameEvent]:
	var events: Array[GameEvent] = pending_events.duplicate()
	pending_events.clear()
	return events


func set_weapon_system(system) -> void:
	weapon_system = system


func set_building_system(system) -> void:
	building_system = system


func set_inventory_system(system) -> void:
	inventory_system = system
