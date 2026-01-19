class_name WeaponSystem
extends RefCounted
## Hitscan weapon logic with spread and recoil

var game_simulation: GameSimulation
var physics_space: PhysicsDirectSpaceState3D

# Player weapon state: player_id -> WeaponState
var weapon_states: Dictionary = {}


class WeaponState:
	var weapon_def: WeaponDef
	var current_ammo: int = 30
	var reserve_ammo: int = 90
	var current_spread: float = 0.0
	var last_fire_time: float = 0.0
	var is_reloading: bool = false
	var reload_end_time: float = 0.0


func _init(simulation: GameSimulation) -> void:
	game_simulation = simulation


func set_physics_space(space: PhysicsDirectSpaceState3D) -> void:
	physics_space = space


func equip_weapon(player_id: int, weapon_def: WeaponDef) -> void:
	var state: WeaponState = WeaponState.new()
	state.weapon_def = weapon_def
	state.current_ammo = weapon_def.magazine_size
	state.reserve_ammo = weapon_def.max_reserve
	weapon_states[player_id] = state

	EventBus.weapon_equipped.emit(player_id, weapon_def.weapon_id)
	EventBus.ammo_changed.emit(player_id, weapon_def.weapon_id, state.current_ammo, weapon_def.magazine_size)


func get_weapon_state(player_id: int) -> WeaponState:
	return weapon_states.get(player_id)


func try_fire(player_id: int, player_state: PlayerState) -> bool:
	var weapon_state: WeaponState = weapon_states.get(player_id) as WeaponState
	if not weapon_state or not weapon_state.weapon_def:
		return false

	var current_time: float = Time.get_ticks_msec() / 1000.0
	var weapon: WeaponDef = weapon_state.weapon_def

	# Check reload
	if weapon_state.is_reloading:
		if current_time >= weapon_state.reload_end_time:
			_finish_reload(player_id, weapon_state)
		else:
			return false

	# Check fire rate
	if current_time - weapon_state.last_fire_time < weapon.get_fire_interval():
		return false

	# Check ammo
	if weapon_state.current_ammo <= 0:
		start_reload(player_id)
		return false

	# Fire!
	weapon_state.current_ammo -= 1
	weapon_state.last_fire_time = current_time

	# Calculate spread direction
	var spread: float = weapon_state.current_spread
	var look_dir: Vector3 = player_state.get_look_direction()
	var fire_dir: Vector3 = _apply_spread(look_dir, spread)

	# Fire position (from camera/eyes)
	var fire_pos: Vector3 = player_state.position + Vector3(0, 1.5, 0)

	# Increase spread
	weapon_state.current_spread = minf(
		weapon_state.current_spread + weapon.spread_increase,
		weapon.max_spread
	)

	# Emit fire event
	EventBus.weapon_fired.emit(player_id, weapon.weapon_id, fire_pos, fire_dir)
	EventBus.ammo_changed.emit(player_id, weapon.weapon_id, weapon_state.current_ammo, weapon.magazine_size)

	# Perform hitscan
	_do_hitscan(player_id, fire_pos, fire_dir, weapon)

	return true


func _apply_spread(direction: Vector3, spread: float) -> Vector3:
	if spread <= 0:
		return direction

	# Random spread within cone
	var random_angle: float = randf() * TAU
	var random_spread: float = randf() * spread

	# Create perpendicular vectors
	var up: Vector3 = Vector3.UP
	if absf(direction.dot(up)) > 0.99:
		up = Vector3.RIGHT

	var right: Vector3 = direction.cross(up).normalized()
	var actual_up: Vector3 = right.cross(direction).normalized()

	# Apply spread
	var spread_dir: Vector3 = direction.rotated(right, random_spread * cos(random_angle))
	spread_dir = spread_dir.rotated(actual_up, random_spread * sin(random_angle))

	return spread_dir.normalized()


func _do_hitscan(player_id: int, origin: Vector3, direction: Vector3, weapon: WeaponDef) -> void:
	if not physics_space:
		return

	var end: Vector3 = origin + direction * weapon.max_range

	var query: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(origin, end)
	query.collide_with_bodies = true
	query.collide_with_areas = false
	# Exclude self (collision mask can be set as needed)

	var result: Dictionary = physics_space.intersect_ray(query)

	if result.is_empty():
		return

	var hit_position: Vector3 = result.position
	var hit_collider: Object = result.collider
	var hit_normal: Vector3 = result.normal

	# Check if hit a target with health
	var distance: float = origin.distance_to(hit_position)
	var damage: float = weapon.calculate_damage(distance, false)

	# Check if target has a damage receiver
	if hit_collider.has_method("take_damage"):
		hit_collider.take_damage(damage, player_id)

	# Emit hit event
	var target_id: int = hit_collider.get_instance_id() if hit_collider else -1
	EventBus.weapon_hit.emit(player_id, target_id, damage, hit_position)


func start_reload(player_id: int) -> void:
	var weapon_state: WeaponState = weapon_states.get(player_id) as WeaponState
	if not weapon_state or weapon_state.is_reloading:
		return

	if weapon_state.reserve_ammo <= 0:
		return

	if weapon_state.current_ammo >= weapon_state.weapon_def.magazine_size:
		return

	weapon_state.is_reloading = true
	var current_time: float = Time.get_ticks_msec() / 1000.0
	weapon_state.reload_end_time = current_time + weapon_state.weapon_def.reload_time


func _finish_reload(player_id: int, weapon_state: WeaponState) -> void:
	var weapon: WeaponDef = weapon_state.weapon_def
	var needed: int = weapon.magazine_size - weapon_state.current_ammo
	var available: int = mini(needed, weapon_state.reserve_ammo)

	weapon_state.current_ammo += available
	weapon_state.reserve_ammo -= available
	weapon_state.is_reloading = false

	EventBus.ammo_changed.emit(player_id, weapon.weapon_id, weapon_state.current_ammo, weapon.magazine_size)


func update(delta: float) -> void:
	# Recover spread over time
	for player_id in weapon_states:
		var state: WeaponState = weapon_states[player_id] as WeaponState
		if state and state.weapon_def:
			state.current_spread = maxf(
				state.current_spread - state.weapon_def.spread_recovery * delta,
				state.weapon_def.base_spread
			)


func add_ammo(player_id: int, amount: int) -> void:
	var weapon_state: WeaponState = weapon_states.get(player_id) as WeaponState
	if weapon_state:
		weapon_state.reserve_ammo = mini(
			weapon_state.reserve_ammo + amount,
			weapon_state.weapon_def.max_reserve
		)
