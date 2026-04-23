class_name Chunk
extends Node3D

@export var chunk_length: float = 20.0
@export var weight: float = 1.0
@export var tags: Array[StringName] = []

# Optional: if you want exact snap points instead of relying only on chunk_length
@export var use_markers: bool = true

@onready var start_marker: Marker3D = get_node_or_null("StartMarker")
@onready var end_marker: Marker3D = get_node_or_null("EndMarker")


func get_start_position() -> Vector3:
	if use_markers and start_marker != null:
		return start_marker.global_position
	return global_position


func get_end_position() -> Vector3:
	if use_markers and end_marker != null:
		return end_marker.global_position
	return global_position + Vector3(0.0, 0.0, -chunk_length)


func get_length() -> float:
	if use_markers and start_marker != null and end_marker != null:
		return start_marker.global_position.distance_to(end_marker.global_position)
	return chunk_length
