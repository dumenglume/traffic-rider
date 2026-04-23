class_name HitFlashComponent
extends Node

@export var mesh_path: NodePath
@export var flash_duration: float = 0.05
@export_range(0.0, 1.0, 0.01) var flash_alpha: float = 0.75

var _mesh: MeshInstance3D = null
var _material: StandardMaterial3D = null
var _flash_tween: Tween = null


func _ready() -> void:
	_mesh = get_node_or_null(mesh_path) as MeshInstance3D
	if _mesh == null:
		push_warning("HitFlashComponent: mesh_path does not point to a MeshInstance3D.")
		return

	var source_material := _mesh.material_overlay
	if source_material == null:
		push_warning("HitFlashComponent: mesh has no material_overlay assigned.")
		return

	_material = source_material.duplicate() as StandardMaterial3D
	if _material == null:
		push_warning("HitFlashComponent: material_overlay is not a StandardMaterial3D.")
		return

	_mesh.material_overlay = _material
	_set_alpha(0.0)


func flash() -> void:
	if _material == null:
		return

	if _flash_tween != null and _flash_tween.is_valid():
		_flash_tween.kill()

	_set_alpha(flash_alpha)

	_flash_tween = create_tween()
	_flash_tween.tween_method(_set_alpha, flash_alpha, 0.0, flash_duration)


func _set_alpha(value: float) -> void:
	if _material == null:
		return

	var color := _material.albedo_color
	color.a = value
	_material.albedo_color = color
