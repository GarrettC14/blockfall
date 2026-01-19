extends GutTest
## Unit tests for InventoryData

var inventory: InventoryData


func before_each() -> void:
	inventory = InventoryData.create(1)


func test_create_initializes_correctly() -> void:
	assert_eq(inventory.player_id, 1, "Player ID should be set")
	assert_eq(inventory.active_slot, 0, "Active slot should be 0")
	assert_eq(inventory.wood, 0, "Wood should start at 0")
	assert_eq(inventory.stone, 0, "Stone should start at 0")
	assert_eq(inventory.metal, 0, "Metal should start at 0")
	assert_eq(inventory.weapon_slots.size(), InventoryData.MAX_WEAPON_SLOTS,
		"Should have correct number of weapon slots")


func test_has_weapon_returns_false_when_empty() -> void:
	assert_false(inventory.has_weapon(), "Should return false with no weapons")


func test_add_weapon_to_empty_slot() -> void:
	var weapon: WeaponDef = WeaponDef.new()
	weapon.weapon_id = "rifle"

	var result: bool = inventory.add_weapon(weapon)

	assert_true(result, "Should successfully add weapon")
	assert_true(inventory.has_weapon(), "Should have weapon after adding")
	assert_eq(inventory.weapon_slots[0], weapon, "Weapon should be in first slot")


func test_get_active_weapon_returns_correct_weapon() -> void:
	var weapon: WeaponDef = WeaponDef.new()
	weapon.weapon_id = "rifle"
	inventory.add_weapon(weapon)

	var active: WeaponDef = inventory.get_active_weapon()

	assert_eq(active, weapon, "Should return the active weapon")


func test_set_active_slot_changes_slot() -> void:
	inventory.set_active_slot(2)
	assert_eq(inventory.active_slot, 2, "Active slot should change")


func test_set_active_slot_ignores_invalid_slot() -> void:
	inventory.set_active_slot(100)
	assert_eq(inventory.active_slot, 0, "Active slot should not change for invalid input")

	inventory.set_active_slot(-1)
	assert_eq(inventory.active_slot, 0, "Active slot should not change for negative input")


func test_remove_weapon_returns_weapon() -> void:
	var weapon: WeaponDef = WeaponDef.new()
	weapon.weapon_id = "rifle"
	inventory.add_weapon(weapon)

	var removed: WeaponDef = inventory.remove_weapon(0)

	assert_eq(removed, weapon, "Should return the removed weapon")
	assert_null(inventory.weapon_slots[0], "Slot should be empty after removal")


func test_add_materials_adds_wood() -> void:
	var added: int = inventory.add_materials("wood", 50)

	assert_eq(added, 50, "Should return amount added")
	assert_eq(inventory.wood, 50, "Wood should be 50")


func test_add_materials_adds_stone() -> void:
	inventory.add_materials("stone", 30)
	assert_eq(inventory.stone, 30, "Stone should be 30")


func test_add_materials_adds_metal() -> void:
	inventory.add_materials("metal", 20)
	assert_eq(inventory.metal, 20, "Metal should be 20")


func test_add_materials_respects_max_limit() -> void:
	inventory.wood = InventoryData.MAX_MATERIALS - 10

	var added: int = inventory.add_materials("wood", 50)

	assert_eq(added, 10, "Should only add up to max")
	assert_eq(inventory.wood, InventoryData.MAX_MATERIALS, "Wood should be at max")


func test_remove_materials_succeeds_when_enough() -> void:
	inventory.wood = 100

	var result: bool = inventory.remove_materials("wood", 50)

	assert_true(result, "Should succeed when enough materials")
	assert_eq(inventory.wood, 50, "Wood should be reduced")


func test_remove_materials_fails_when_not_enough() -> void:
	inventory.wood = 30

	var result: bool = inventory.remove_materials("wood", 50)

	assert_false(result, "Should fail when not enough materials")
	assert_eq(inventory.wood, 30, "Wood should not change")


func test_get_material_count_returns_correct_values() -> void:
	inventory.wood = 100
	inventory.stone = 50
	inventory.metal = 25

	assert_eq(inventory.get_material_count("wood"), 100, "Wood count should be correct")
	assert_eq(inventory.get_material_count("stone"), 50, "Stone count should be correct")
	assert_eq(inventory.get_material_count("metal"), 25, "Metal count should be correct")
	assert_eq(inventory.get_material_count("invalid"), 0, "Invalid type should return 0")


func test_can_afford_returns_true_when_enough() -> void:
	inventory.wood = 100

	assert_true(inventory.can_afford("wood", 50), "Should afford 50 wood")
	assert_true(inventory.can_afford("wood", 100), "Should afford exactly 100 wood")


func test_can_afford_returns_false_when_not_enough() -> void:
	inventory.wood = 30

	assert_false(inventory.can_afford("wood", 50), "Should not afford 50 wood")
