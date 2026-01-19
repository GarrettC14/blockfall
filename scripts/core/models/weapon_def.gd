class_name WeaponDef
extends Resource
## Resource class for weapon stats

@export var weapon_id: String = "rifle"
@export var display_name: String = "Assault Rifle"

@export_group("Damage")
@export var damage: float = 25.0
@export var headshot_multiplier: float = 2.0
@export var falloff_start: float = 30.0  # Distance where damage starts falling off
@export var falloff_end: float = 80.0  # Distance where minimum damage is reached
@export var min_damage_multiplier: float = 0.5

@export_group("Fire Rate")
@export var fire_rate: float = 10.0  # Rounds per second
@export var is_automatic: bool = true

@export_group("Accuracy")
@export var base_spread: float = 0.02  # Radians
@export var max_spread: float = 0.08
@export var spread_increase: float = 0.01  # Per shot
@export var spread_recovery: float = 0.15  # Per second
@export var recoil_vertical: float = 0.02
@export var recoil_horizontal: float = 0.01

@export_group("Ammo")
@export var magazine_size: int = 30
@export var max_reserve: int = 90
@export var reload_time: float = 2.0

@export_group("Range")
@export var max_range: float = 200.0


func get_fire_interval() -> float:
	return 1.0 / fire_rate


func calculate_damage(distance: float, is_headshot: bool = false) -> float:
	var dmg: float = damage

	# Apply falloff
	if distance > falloff_start:
		var falloff_progress: float = clampf(
			(distance - falloff_start) / (falloff_end - falloff_start),
			0.0, 1.0
		)
		var multiplier: float = lerpf(1.0, min_damage_multiplier, falloff_progress)
		dmg *= multiplier

	# Apply headshot
	if is_headshot:
		dmg *= headshot_multiplier

	return dmg
