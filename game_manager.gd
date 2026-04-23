extends Node

## Base forward speed in m/s. 36 = 80 mph, 89 = 200 mph.
@export_range(35.0, 90.0) var base_speed: float = 40.0
## How fast the speed multiplier ramps up when boost is held.
@export var boost_acceleration: float = 2.0
## How fast the speed multiplier returns to 1.0 when boost is released.
@export var boost_deceleration: float = 1.5
## Speed multiplier applied immediately on collision.
@export var collision_speed_penalty: float = 0.5

const BOOST_MULTIPLIER: float = 1.5

var speed_multiplier: float = 1.0
var scroll_speed: float = 0.0
var is_boosting: bool = false
var is_playing: bool = false


func _ready() -> void:
	SignalBus.player_collision.connect(_on_player_collision)
	SignalBus.game_over.connect(_on_game_over)
	SignalBus.game_started.connect(_on_game_started)


func _process(delta: float) -> void:
	if not is_playing:
		return
	is_boosting = Input.is_action_pressed("boost")
	var target := BOOST_MULTIPLIER if is_boosting else 1.0
	var rate := boost_acceleration if is_boosting else boost_deceleration
	speed_multiplier = move_toward(speed_multiplier, target, rate * delta)
	scroll_speed = base_speed * speed_multiplier


func _on_game_started() -> void:
	is_playing = true
	speed_multiplier = 1.0
	scroll_speed = base_speed


func _on_game_over() -> void:
	is_playing = false


func get_mph() -> float:
	return scroll_speed * 2.237


func get_kmh() -> float:
	return scroll_speed * 3.6


func _on_player_collision() -> void:
	speed_multiplier = collision_speed_penalty
