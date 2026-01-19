extends GutTest
## Unit tests for WeaponDef

var weapon: WeaponDef


func before_each() -> void:
	weapon = WeaponDef.new()
	weapon.weapon_id = "rifle"
	weapon.damage = 25.0
	weapon.headshot_multiplier = 2.0
	weapon.falloff_start = 30.0
	weapon.falloff_end = 80.0
	weapon.min_damage_multiplier = 0.5
	weapon.fire_rate = 10.0
	weapon.magazine_size = 30


func test_get_fire_interval_calculates_correctly() -> void:
	weapon.fire_rate = 10.0
	assert_almost_eq(weapon.get_fire_interval(), 0.1, 0.001,
		"Fire interval should be 1/fire_rate")

	weapon.fire_rate = 5.0
	assert_almost_eq(weapon.get_fire_interval(), 0.2, 0.001,
		"Fire interval should update with fire rate")


func test_calculate_damage_at_close_range() -> void:
	var damage: float = weapon.calculate_damage(10.0)  # Within falloff_start

	assert_eq(damage, 25.0, "Damage should be full at close range")


func test_calculate_damage_at_falloff_start() -> void:
	var damage: float = weapon.calculate_damage(30.0)  # At falloff_start

	assert_eq(damage, 25.0, "Damage should be full at falloff start")


func test_calculate_damage_at_falloff_end() -> void:
	var damage: float = weapon.calculate_damage(80.0)  # At falloff_end

	assert_almost_eq(damage, 12.5, 0.01, "Damage should be min at falloff end")


func test_calculate_damage_beyond_falloff() -> void:
	var damage: float = weapon.calculate_damage(100.0)  # Beyond falloff_end

	assert_almost_eq(damage, 12.5, 0.01, "Damage should stay at min beyond falloff")


func test_calculate_damage_at_midpoint_falloff() -> void:
	# Midpoint is 55 meters (30 + (80-30)/2)
	var damage: float = weapon.calculate_damage(55.0)

	# At midpoint, multiplier should be 0.75 (average of 1.0 and 0.5)
	var expected := 25.0 * 0.75
	assert_almost_eq(damage, expected, 0.1, "Damage should be interpolated at midpoint")


func test_calculate_damage_with_headshot() -> void:
	var damage: float = weapon.calculate_damage(10.0, true)

	assert_eq(damage, 50.0, "Headshot should double damage")


func test_calculate_damage_headshot_with_falloff() -> void:
	var damage: float = weapon.calculate_damage(80.0, true)

	# 12.5 * 2 = 25
	assert_almost_eq(damage, 25.0, 0.01,
		"Headshot multiplier should apply after falloff")
