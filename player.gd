class_name Player
extends CharacterBody3D

@export var movement_strategy: MovementStrategy
@export var lane_half_width: float = 1.5
@export var tilt_amount: float = 10.0
@export var tilt_speed: float = 8.0
@export var tilt_speed_reference: float = 10.0
@export var vehicle_model: Node3D

const COLLISION_COOLDOWN: float = 1.0
const CLOSE_CALL_COOLDOWN: float = 0.5

var _collision_cooldown: float = 0.0
var _close_call_cooldown: float = 0.0
var _scooter: Node3D
var _vehicle_tilt: float = 0.0
var _active_close_call_areas: Dictionary = {}

@export var flash_component: FlashComponent

@onready var hurt_box_area: Area3D = %HurtBoxArea
@onready var close_call_area: Area3D = %CloseCallArea


func _ready() -> void:
	hurt_box_area.area_entered.connect(_on_vehicle_hit)
	close_call_area.area_entered.connect(_on_close_call)
	close_call_area.area_exited.connect(_on_close_call_exit)
	SignalBus.game_started.connect(_on_game_started)


func _on_game_started() -> void:
	position.x = 0.0
	velocity = Vector3.ZERO
	_collision_cooldown = 0.0
	_close_call_cooldown = 0.0
	_active_close_call_areas.clear()
	if movement_strategy != null:
		movement_strategy.reset()


func _physics_process(delta: float) -> void:
	_collision_cooldown = maxf(0.0, _collision_cooldown - delta)
	_close_call_cooldown = maxf(0.0, _close_call_cooldown - delta)

	if movement_strategy != null and GameManager.is_playing:
		var input_dir := Input.get_axis("move_left", "move_right")
		movement_strategy.process(self, delta, input_dir)

	move_and_slide()

	position.x = clampf(position.x, -lane_half_width, lane_half_width)

	_update_vehicle_tilt(delta)


func _update_vehicle_tilt(delta: float) -> void:
	if vehicle_model == null:
		return
	var target := -clampf(velocity.x / tilt_speed_reference, -1.0, 1.0) * tilt_amount
	_vehicle_tilt = lerpf(_vehicle_tilt, target, tilt_speed * delta)
	vehicle_model.rotation_degrees.z = _vehicle_tilt


func _on_vehicle_hit(_area: Area3D) -> void:
	if _collision_cooldown > 0.0:
		return
	_collision_cooldown = COLLISION_COOLDOWN
	if flash_component != null:
		flash_component.flash_for_duration(COLLISION_COOLDOWN)
	SignalBus.player_collision.emit()


func _on_close_call(area: Area3D) -> void:
	if _close_call_cooldown > 0.0:
		return
	var id := area.get_instance_id()
	if _active_close_call_areas.has(id):
		return
	_active_close_call_areas[id] = true
	_close_call_cooldown = CLOSE_CALL_COOLDOWN
	SignalBus.close_call.emit()


func _on_close_call_exit(area: Area3D) -> void:
	_active_close_call_areas.erase(area.get_instance_id())
