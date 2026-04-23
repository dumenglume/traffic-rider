class_name HoverNodeComponent extends Node

@export var _target: Node3D

@export var hover_height: float = 0.25
@export var hover_speed: float = 4.0

var _base_y: float
var _time: float = 0.0

func _ready() -> void:
	_base_y = _target.position.y


func _process(delta: float) -> void:
	_time += delta * hover_speed
	_target.position.y = _base_y + sin(_time) * hover_height
