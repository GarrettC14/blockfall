extends Node
## Global event bus for decoupled communication between systems

# Player events
signal player_spawned(player_id: int, position: Vector3)
signal player_landed(player_id: int)
signal player_damaged(player_id: int, damage: float, source: String)
signal player_died(player_id: int)
signal player_state_changed(player_id: int, old_state: String, new_state: String)

# Movement events
signal movement_state_changed(player_id: int, state: String)

# Weapon events
signal weapon_fired(player_id: int, weapon_id: String, position: Vector3, direction: Vector3)
signal weapon_hit(player_id: int, target_id: int, damage: float, hit_position: Vector3)
signal weapon_equipped(player_id: int, weapon_id: String)
signal ammo_changed(player_id: int, weapon_id: String, current: int, max_ammo: int)

# Building events
signal build_mode_entered(player_id: int)
signal build_mode_exited(player_id: int)
signal build_piece_selected(player_id: int, piece_type: String)
signal build_piece_placed(player_id: int, piece_type: String, position: Vector3, rotation: float)
signal build_preview_updated(position: Vector3, rotation: float, valid: bool)

# Inventory events
signal item_picked_up(player_id: int, item_type: String, item_data: Dictionary)
signal inventory_updated(player_id: int, inventory_data: Dictionary)
signal materials_changed(player_id: int, wood: int, stone: int, metal: int)

# Game flow events
signal game_started()
signal game_paused()
signal game_resumed()
signal game_ended(winner_id: int)

# Input events (from mobile HUD)
signal joystick_input(joystick_id: String, direction: Vector2)
signal button_pressed(button_id: String)
signal button_released(button_id: String)
