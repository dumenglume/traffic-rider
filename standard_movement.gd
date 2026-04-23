class_name StandardMovement
extends MovementStrategy

@export var max_speed: float = 8.0
@export var acceleration: float = 20.0
@export var deceleration: float = 30.0

var _lateral_velocity: float = 0.0


func process(body: CharacterBody3D, delta: float, input_dir: float) -> void:
	if not is_zero_approx(input_dir):
		var opposing := not is_zero_approx(_lateral_velocity) and signf(input_dir) != signf(_lateral_velocity)
		var rate := acceleration + deceleration if opposing else acceleration
		_lateral_velocity = move_toward(_lateral_velocity, input_dir * max_speed, rate * delta)
	else:
		_lateral_velocity = move_toward(_lateral_velocity, 0.0, deceleration * delta)

	body.velocity.x = _lateral_velocity


func reset() -> void:
	_lateral_velocity = 0.0
