class_name PlayerCamera
extends Camera3D

# -- Lean --
@export var lean_amount: float = 8.0
@export var lean_speed: float = 2.0
@export var max_speed_reference: float = 15.0
## Metres the camera shifts sideways per degree of lean roll.
@export var lean_sway: float = 0.012
## How fast the lateral sway position catches up to its target.
@export var lean_sway_speed: float = 6.0

# -- Head bob --
@export var bob_speed: float = 8.0
@export var bob_amplitude: float = 0.015
## Bob frequency multiplier at full boost.
@export var bob_speed_scale: float = 2.0

# -- Shake --
## Trauma added per second at full speed. trauma^2 drives actual shake magnitude.
@export var max_speed_trauma: float = 0.25
@export var trauma_decay: float = 2.5
@export var max_shake_pitch: float = 0.6
@export var max_shake_yaw: float = 0.3
@export var max_shake_roll: float = 0.4

# -- Boost lean --
## Degrees to pitch down when at full boost.
@export var boost_lean_pitch: float = 1.0
## Units to drop the camera when at full boost (crouch effect).
@export var boost_lean_crouch: float = 0.03
## Units to move the camera forward when at full boost.
@export var boost_lean_forward: float = 0.1
@export var boost_lean_speed: float = 3.0

# -- FOV --
@export var base_fov: float = 65.0
@export var boost_fov: float = 90.0
@export var fov_speed: float = 5.0

var _player: CharacterBody3D

var _lean_z: float = 0.0
var _sway_x: float = 0.0
var _prev_velocity_x: float = 0.0
var _boost_pitch: float = 0.0
var _boost_crouch: float = 0.0
var _boost_forward: float = 0.0

var _trauma: float = 0.0
var _bob_time: float = 0.0
var _base_position: Vector3


func _ready() -> void:
	_player = get_parent() as CharacterBody3D
	_base_position = position

	SignalBus.player_collision.connect(func(): add_trauma(40.0))


## Call this from the collision system to trigger an impact shake.
## amount should be in [0..1]; 0.8 is a solid hit, 1.0 is maximum.
func add_trauma(amount: float) -> void:
	_trauma = minf(_trauma + amount, 1.0)


func _process(delta: float) -> void:
	if _player == null:
		return

	var speed_ratio: float = clampf(GameManager.scroll_speed / (GameManager.base_speed * 1.5), 0.0, 1.0)

	_update_lean(delta)
	_update_boost_lean(delta)
	_update_bob(delta, speed_ratio)
	_update_fov(delta)
	_update_shake(delta, speed_ratio)


func _update_lean(delta: float) -> void:
	var vel_x := _player.velocity.x
	var turn_rate := absf(vel_x - _prev_velocity_x) / delta
	_prev_velocity_x = vel_x

	var normalized := clampf(vel_x / max_speed_reference, -1.0, 1.0)
	var target_lean := -normalized * lean_amount
	var effective_speed := minf(lean_speed + turn_rate / max_speed_reference, lean_speed * 4.0)
	_lean_z = lerpf(_lean_z, target_lean, effective_speed * delta)


func _update_boost_lean(delta: float) -> void:
	var boosting := GameManager.is_boosting
	_boost_pitch   = lerpf(_boost_pitch,   boost_lean_pitch    if boosting else 0.0, boost_lean_speed * delta)
	_boost_crouch  = lerpf(_boost_crouch,  boost_lean_crouch   if boosting else 0.0, boost_lean_speed * delta)
	_boost_forward = lerpf(_boost_forward, boost_lean_forward  if boosting else 0.0, boost_lean_speed * delta)


func _update_bob(delta: float, speed_ratio: float) -> void:
	_bob_time += delta * bob_speed * lerpf(1.0, bob_speed_scale, speed_ratio)
	_sway_x = lerpf(_sway_x, -_lean_z * lean_sway, lean_sway_speed * delta)

	position.x = _base_position.x + _sway_x
	position.y = _base_position.y + sin(_bob_time) * bob_amplitude * speed_ratio - _boost_crouch
	position.z = _base_position.z - _boost_forward


func _update_fov(delta: float) -> void:
	var target_fov := boost_fov if GameManager.is_boosting else base_fov
	fov = lerpf(fov, target_fov, fov_speed * delta)


func _update_shake(delta: float, speed_ratio: float) -> void:
	# Speed-based trauma provides a continuous shake floor.
	var effective_trauma := maxf(_trauma, speed_ratio * max_speed_trauma)
	_trauma = maxf(0.0, _trauma - trauma_decay * delta)

	var shake := effective_trauma * effective_trauma
	var pitch := randf_range(-1.0, 1.0) * max_shake_pitch * shake
	var yaw   := randf_range(-1.0, 1.0) * max_shake_yaw   * shake
	var roll  := randf_range(-1.0, 1.0) * max_shake_roll  * shake

	rotation_degrees.x = _boost_pitch + pitch
	rotation_degrees.y = yaw
	rotation_degrees.z = _lean_z + roll
