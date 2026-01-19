class_name InventoryData
extends RefCounted
## Player inventory - weapon slots, ammo, and materials

const MAX_WEAPON_SLOTS := 5
const MAX_MATERIALS := 999

var player_id: int = 0

# Weapon slots (null = empty)
var weapon_slots: Array = []  # Array of WeaponDef or null
var active_slot: int = 0

# Materials
var wood: int = 0
var stone: int = 0
var metal: int = 0


func _init() -> void:
	weapon_slots.resize(MAX_WEAPON_SLOTS)
	for i in MAX_WEAPON_SLOTS:
		weapon_slots[i] = null


static func create(id: int) -> InventoryData:
	var inv: InventoryData = InventoryData.new()
	inv.player_id = id
	return inv


func get_active_weapon() -> WeaponDef:
	if active_slot >= 0 and active_slot < weapon_slots.size():
		return weapon_slots[active_slot]
	return null


func set_active_slot(slot: int) -> void:
	if slot >= 0 and slot < MAX_WEAPON_SLOTS:
		active_slot = slot


func add_weapon(weapon: WeaponDef) -> bool:
	# First try to find empty slot
	for i in weapon_slots.size():
		if weapon_slots[i] == null:
			weapon_slots[i] = weapon
			return true

	# No empty slot - replace active slot
	weapon_slots[active_slot] = weapon
	return true


func remove_weapon(slot: int) -> WeaponDef:
	if slot >= 0 and slot < weapon_slots.size():
		var weapon: WeaponDef = weapon_slots[slot]
		weapon_slots[slot] = null
		return weapon
	return null


func has_weapon() -> bool:
	for slot in weapon_slots:
		if slot != null:
			return true
	return false


func add_materials(material_type: String, amount: int) -> int:
	var added: int = 0
	match material_type:
		"wood":
			added = mini(amount, MAX_MATERIALS - wood)
			wood += added
		"stone":
			added = mini(amount, MAX_MATERIALS - stone)
			stone += added
		"metal":
			added = mini(amount, MAX_MATERIALS - metal)
			metal += added
	return added


func remove_materials(material_type: String, amount: int) -> bool:
	match material_type:
		"wood":
			if wood >= amount:
				wood -= amount
				return true
		"stone":
			if stone >= amount:
				stone -= amount
				return true
		"metal":
			if metal >= amount:
				metal -= amount
				return true
	return false


func get_material_count(material_type: String) -> int:
	match material_type:
		"wood":
			return wood
		"stone":
			return stone
		"metal":
			return metal
	return 0


func can_afford(material_type: String, amount: int) -> bool:
	return get_material_count(material_type) >= amount


func to_dictionary() -> Dictionary:
	return {
		"player_id": player_id,
		"active_slot": active_slot,
		"wood": wood,
		"stone": stone,
		"metal": metal,
		"has_weapon": has_weapon(),
	}
