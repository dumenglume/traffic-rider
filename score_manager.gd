extends Node

const CLOSE_CALL_BASE: int = 100
const CLOSE_CALL_GRACE: float = 0.5

var score: int = 0
var combo: int = 1

var _collision_grace: float = 0.0


func _ready() -> void:
	SignalBus.close_call.connect(_on_close_call)
	SignalBus.player_collision.connect(_on_collision)
	SignalBus.game_started.connect(reset)


func _process(delta: float) -> void:
	if not GameManager.is_playing:
		return
	_collision_grace = maxf(0.0, _collision_grace - delta)
	score += 1


func _on_close_call() -> void:
	if _collision_grace > 0.0:
		return
	score += CLOSE_CALL_BASE #* combo
	combo += 1


func _on_collision() -> void:
	combo = 1
	_collision_grace = CLOSE_CALL_GRACE


func reset() -> void:
	score = 0
	combo = 1
	_collision_grace = 0.0
