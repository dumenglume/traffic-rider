extends Node3D

@export var visual_root: Node3D
var _player_ref: DungeonPlayer

func _ready() -> void:
	SignalBus.player_spawned.connect(assign_target)


func assign_target(target: DungeonPlayer) -> void:
	_player_ref = target


func _process(_delta: float) -> void:
	if _player_ref == null:
		return
	if not is_instance_valid(_player_ref):
		return

	var target_pos := _player_ref.global_position
	var self_pos := global_position
	target_pos.y = self_pos.y

	if visual_root != null:
		visual_root.look_at(target_pos, Vector3.UP)
		visual_root.rotate_y(PI)
	else:
		look_at(target_pos, Vector3.UP)
		rotate_y(PI)
