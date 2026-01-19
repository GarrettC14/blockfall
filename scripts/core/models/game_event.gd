class_name GameEvent
extends RefCounted
## Event envelope with factory methods for game events

enum EventType {
	PLAYER_SPAWNED,
	PLAYER_LANDED,
	PLAYER_DAMAGED,
	PLAYER_DIED,
	WEAPON_FIRED,
	WEAPON_HIT,
	BUILD_PLACED,
	ITEM_PICKED_UP,
}

var event_type: EventType
var timestamp: float
var data: Dictionary


func _init(type: EventType, event_data: Dictionary = {}) -> void:
	event_type = type
	timestamp = Time.get_ticks_msec() / 1000.0
	data = event_data


# Factory methods

static func player_spawned(player_id: int, position: Vector3) -> GameEvent:
	return GameEvent.new(EventType.PLAYER_SPAWNED, {
		"player_id": player_id,
		"position": position,
	})


static func player_landed(player_id: int) -> GameEvent:
	return GameEvent.new(EventType.PLAYER_LANDED, {
		"player_id": player_id,
	})


static func player_damaged(player_id: int, damage: float, source: String) -> GameEvent:
	return GameEvent.new(EventType.PLAYER_DAMAGED, {
		"player_id": player_id,
		"damage": damage,
		"source": source,
	})


static func player_died(player_id: int, killer_id: int = -1) -> GameEvent:
	return GameEvent.new(EventType.PLAYER_DIED, {
		"player_id": player_id,
		"killer_id": killer_id,
	})


static func weapon_fired(player_id: int, weapon_id: String, position: Vector3, direction: Vector3) -> GameEvent:
	return GameEvent.new(EventType.WEAPON_FIRED, {
		"player_id": player_id,
		"weapon_id": weapon_id,
		"position": position,
		"direction": direction,
	})


static func weapon_hit(player_id: int, target_id: int, damage: float, hit_position: Vector3) -> GameEvent:
	return GameEvent.new(EventType.WEAPON_HIT, {
		"player_id": player_id,
		"target_id": target_id,
		"damage": damage,
		"hit_position": hit_position,
	})


static func build_placed(player_id: int, piece_type: String, position: Vector3, rotation: float) -> GameEvent:
	return GameEvent.new(EventType.BUILD_PLACED, {
		"player_id": player_id,
		"piece_type": piece_type,
		"position": position,
		"rotation": rotation,
	})


static func item_picked_up(player_id: int, item_type: String, item_data: Dictionary) -> GameEvent:
	return GameEvent.new(EventType.ITEM_PICKED_UP, {
		"player_id": player_id,
		"item_type": item_type,
		"item_data": item_data,
	})
