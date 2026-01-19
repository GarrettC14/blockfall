class_name InventorySystem
extends RefCounted
## Pickup logic and inventory management

const INTERACT_RANGE := 3.0

var game_simulation: GameSimulation
var weapon_system: WeaponSystem

# Player inventories: player_id -> InventoryData
var inventories: Dictionary = {}

# Loot items in world (managed externally, we just reference them)
var nearby_loot: Array = []  # Array of loot item nodes


func _init(simulation: GameSimulation) -> void:
	game_simulation = simulation


func set_weapon_system(system: WeaponSystem) -> void:
	weapon_system = system


func create_inventory(player_id: int) -> InventoryData:
	var inv: InventoryData = InventoryData.create(player_id)
	inventories[player_id] = inv
	_emit_inventory_update(player_id)
	return inv


func get_inventory(player_id: int) -> InventoryData:
	return inventories.get(player_id)


func try_interact(player_id: int, player_state: PlayerState) -> bool:
	# This would typically be called with raycast results from presentation layer
	# For now, we'll emit an event that the presentation can handle
	return false


func pickup_weapon(player_id: int, weapon: WeaponDef) -> bool:
	var inv: InventoryData = inventories.get(player_id) as InventoryData
	if not inv:
		return false

	if inv.add_weapon(weapon):
		# Equip if first weapon
		if weapon_system:
			weapon_system.equip_weapon(player_id, weapon)

		EventBus.item_picked_up.emit(player_id, "weapon", {"weapon_id": weapon.weapon_id})
		_emit_inventory_update(player_id)
		return true

	return false


func pickup_ammo(player_id: int, amount: int) -> bool:
	if weapon_system:
		weapon_system.add_ammo(player_id, amount)
		EventBus.item_picked_up.emit(player_id, "ammo", {"amount": amount})
		return true
	return false


func pickup_materials(player_id: int, material_type: String, amount: int) -> int:
	var inv: InventoryData = inventories.get(player_id) as InventoryData
	if not inv:
		return 0

	var added: int = inv.add_materials(material_type, amount)
	if added > 0:
		EventBus.item_picked_up.emit(player_id, "material", {
			"type": material_type,
			"amount": added
		})
		_emit_materials_update(player_id, inv)

	return added


func use_materials(player_id: int, material_type: String, amount: int) -> bool:
	var inv: InventoryData = inventories.get(player_id) as InventoryData
	if not inv:
		return false

	if inv.remove_materials(material_type, amount):
		_emit_materials_update(player_id, inv)
		return true

	return false


func can_afford_build(player_id: int, material_type: String, amount: int) -> bool:
	var inv: InventoryData = inventories.get(player_id) as InventoryData
	if not inv:
		return false
	return inv.can_afford(material_type, amount)


func switch_weapon_slot(player_id: int, slot: int) -> void:
	var inv: InventoryData = inventories.get(player_id) as InventoryData
	if not inv:
		return

	inv.set_active_slot(slot)
	var weapon: WeaponDef = inv.get_active_weapon()
	if weapon and weapon_system:
		weapon_system.equip_weapon(player_id, weapon)

	_emit_inventory_update(player_id)


func _emit_inventory_update(player_id: int) -> void:
	var inv: InventoryData = inventories.get(player_id) as InventoryData
	if inv:
		EventBus.inventory_updated.emit(player_id, inv.to_dictionary())


func _emit_materials_update(player_id: int, inv: InventoryData) -> void:
	EventBus.materials_changed.emit(player_id, inv.wood, inv.stone, inv.metal)
