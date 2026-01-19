extends Node
## Manages game flow and state

enum GameState { LOADING, PLAYING, PAUSED, ENDED }

var current_state: GameState = GameState.LOADING
var local_player_id: int = 0

# References to core systems (set during initialization)
var game_simulation: Object = null
var movement_system: Object = null
var weapon_system: Object = null
var building_system: Object = null
var inventory_system: Object = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func start_game() -> void:
	current_state = GameState.PLAYING
	EventBus.game_started.emit()


func pause_game() -> void:
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		get_tree().paused = true
		EventBus.game_paused.emit()


func resume_game() -> void:
	if current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		get_tree().paused = false
		EventBus.game_resumed.emit()


func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		pause_game()
	elif current_state == GameState.PAUSED:
		resume_game()


func end_game(winner_id: int = -1) -> void:
	current_state = GameState.ENDED
	EventBus.game_ended.emit(winner_id)


func is_playing() -> bool:
	return current_state == GameState.PLAYING


func register_systems(simulation: Object, movement: Object, weapon: Object, building: Object, inventory: Object) -> void:
	game_simulation = simulation
	movement_system = movement
	weapon_system = weapon
	building_system = building
	inventory_system = inventory
