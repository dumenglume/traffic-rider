class_name NodeRotator
extends Node3D

@export var rotation_speed := Vector3.ZERO

func _process(delta: float) -> void:
	rotate_x(rotation_speed.x)
	rotate_y(rotation_speed.y)
	rotate_z(rotation_speed.z)
