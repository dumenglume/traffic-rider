class_name Vehicle
extends Node3D

@export var model: MeshInstance3D
@export var collision_size: Vector3 = Vector3(2.0, 1.5, 4.5)

var relative_speed: float = 0.0


func _ready() -> void:
	var area := Area3D.new()
	area.collision_layer = 2
	area.collision_mask = 0
	area.name = "HitArea"
	add_child(area)

	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = collision_size
	shape.shape = box
	shape.position = Vector3(0.0, collision_size.y * 0.5, 0.0)
	area.add_child(shape)

func apply_texture(texture: Texture2D) -> void:
	if texture == null:
		return
		
	if model == null:
		return

	var mat := model.get_active_material(0)
	if mat is StandardMaterial3D:
		var duped := mat.duplicate() as StandardMaterial3D
		duped.albedo_texture = texture
		model.set_surface_override_material(0, duped)
	return
