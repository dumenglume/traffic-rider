class_name Component
extends Node

@export var enabled_on_start: bool = true
@export var target: Node

func _ready() -> void:
	if target == null:
		target = get_parent()
	
	if not enabled_on_start:
		process_mode = Node.PROCESS_MODE_DISABLED
