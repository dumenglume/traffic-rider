class_name PopupLabel2D
extends Node2D

@export var label_path: NodePath
@export var lifetime: float = 0.6
@export var float_distance: float = 32.0
@export var drift_x: float = 12.0
@export var scale_start: Vector2 = Vector2(0.8, 0.8)
@export var scale_peak: Vector2 = Vector2(1.15, 1.15)
@export var scale_end: Vector2 = Vector2(1.0, 1.0)

var _age: float = 0.0
var _start_position: Vector2
var _velocity: Vector2

@onready var label: Label = get_node_or_null(label_path) as Label


func _ready() -> void:
	_start_position = global_position
	_velocity = Vector2(randf_range(-drift_x, drift_x), -float_distance)

	scale = scale_start

	if label == null:
		push_warning("DamagePopup2D: label_path does not point to a Label.")
		queue_free()
		return


func _process(delta: float) -> void:
	_age += delta

	var t := _age / lifetime
	if t >= 1.0:
		queue_free()
		return

	var move_t := 1.0 - pow(1.0 - t, 3.0)
	global_position = _start_position + (_velocity * move_t)

	if t < 0.2:
		var intro_t := t / 0.2
		scale = scale_start.lerp(scale_peak, intro_t)
	else:
		var settle_t := (t - 0.2) / 0.8
		scale = scale_peak.lerp(scale_end, settle_t)

	modulate.a = 1.0 - t


func setup_popup(text: String, color: Color = Color.WHITE) -> void:
	if label == null:
		await ready

	if label != null:
		label.text = text
		label.modulate = color
