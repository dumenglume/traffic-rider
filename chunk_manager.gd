class_name ChunkManager
extends Node3D

@export var chunk_scenes: Array[PackedScene] = []

@export var initial_chunk_count: int = 6
@export var keep_ahead_distance: float = 20.0
@export var cleanup_behind_distance: float = 20.0


@export var use_pooling: bool = false
@export var max_same_chunk_in_a_row: int = 2


@onready var _player: CharacterBody3D = %Player
@onready var _chunks_root: Node3D = %ChunksRoot


var _active_chunks: Array[Chunk] = []
var _pooled_chunks: Dictionary = {} # PackedScene -> Array[Chunk]

var _last_scene: PackedScene = null
var _repeat_count: int = 0


func _ready() -> void:
	if _player == null:
		push_error("ChunkManager: Player node is missing.")
		return

	if _chunks_root == null:
		push_error("ChunkManager: ChunksRoot node is missing.")
		return

	if chunk_scenes.is_empty():
		push_error("ChunkManager: chunk_scenes is empty.")
		return

	reset_chunks()


func _process(delta: float) -> void:
	if _player == null:
		return

	_move_chunks(delta)
	_spawn_ahead_if_needed()
	_cleanup_old_chunks()


func reset_chunks() -> void:
	for chunk in _active_chunks:
		if is_instance_valid(chunk):
			chunk.queue_free()

	_active_chunks.clear()
	_pooled_chunks.clear()
	_last_scene = null
	_repeat_count = 0

	for i in range(initial_chunk_count):
		_spawn_next_chunk()


func _move_chunks(delta: float) -> void:
	var move_amount: float = GameManager.scroll_speed * delta

	for chunk in _active_chunks:
		if not is_instance_valid(chunk):
			continue

		# Chunks move toward the player.
		chunk.global_position.z += move_amount


func _spawn_ahead_if_needed() -> void:
	if _active_chunks.is_empty():
		_spawn_next_chunk()
		return

	var player_z := _player.global_position.z
	var furthest_chunk_end_z := _get_furthest_chunk_end_z()

	# Keep spawning while the furthest spawned end is not far enough ahead.
	# Ahead is more negative in this setup.
	while furthest_chunk_end_z > player_z - keep_ahead_distance:
		_spawn_next_chunk()
		furthest_chunk_end_z = _get_furthest_chunk_end_z()


func _cleanup_old_chunks() -> void:
	if _active_chunks.is_empty():
		return

	var player_z := _player.global_position.z
	var survivors: Array[Chunk] = []

	for chunk in _active_chunks:
		if not is_instance_valid(chunk):
			continue

		var chunk_start_z := chunk.global_position.z

		# Once the chunk origin has moved sufficiently behind the player,
		# recycle or free it.
		if chunk_start_z > player_z + cleanup_behind_distance:
			_recycle_or_free_chunk(chunk)
		else:
			survivors.append(chunk)

	_active_chunks = survivors


func _spawn_next_chunk() -> void:
	var scene := _pick_next_scene()
	if scene == null:
		return

	var chunk := _get_chunk_instance(scene)
	if chunk == null:
		return

	_chunks_root.add_child(chunk)

	# Align this chunk's start marker with the current live end of the road,
	# so seams stay tight regardless of how far chunks have moved since the last spawn.
	var target_z := global_position.z if _active_chunks.is_empty() else _get_furthest_chunk_end_z()
	var start_offset_z := chunk.start_marker.position.z if chunk.use_markers and chunk.start_marker != null else 0.0

	chunk.global_position = Vector3(
		global_position.x,
		global_position.y,
		target_z - start_offset_z
	)

	_active_chunks.append(chunk)
	_update_repeat_tracking(scene)


func _pick_next_scene() -> PackedScene:
	if chunk_scenes.is_empty():
		return null

	var candidates: Array[PackedScene] = []

	for scene in chunk_scenes:
		if scene == null:
			continue

		if max_same_chunk_in_a_row > 0 and scene == _last_scene and _repeat_count >= max_same_chunk_in_a_row:
			continue

		candidates.append(scene)

	if candidates.is_empty():
		candidates = chunk_scenes.duplicate()

	var total_weight := 0.0
	var weighted_chunks: Array = []

	for scene in candidates:
		var temp := scene.instantiate() as Chunk
		if temp == null:
			continue

		var scene_weight := maxf(temp.weight, 0.0)
		temp.queue_free()

		if scene_weight <= 0.0:
			continue

		total_weight += scene_weight
		weighted_chunks.append({
			"scene": scene,
			"weight": scene_weight
		})

	if weighted_chunks.is_empty():
		return candidates[randi() % candidates.size()]

	var roll := randf() * total_weight
	var running := 0.0

	for entry in weighted_chunks:
		running += entry.weight
		if roll <= running:
			return entry.scene

	return weighted_chunks.back().scene


func _get_chunk_instance(scene: PackedScene) -> Chunk:
	if use_pooling:
		if not _pooled_chunks.has(scene):
			_pooled_chunks[scene] = []

		var pool: Array = _pooled_chunks[scene]
		if not pool.is_empty():
			var reused: Chunk = pool.pop_back()
			reused.visible = true
			reused.process_mode = PROCESS_MODE_INHERIT
			return reused

	var chunk := scene.instantiate() as Chunk
	return chunk


func _recycle_or_free_chunk(chunk: Chunk) -> void:
	if chunk == null:
		return

	if use_pooling:
		var source_scene := _find_matching_scene_for_chunk(chunk)
		if source_scene != null:
			chunk.visible = false
			chunk.process_mode = PROCESS_MODE_DISABLED

			if chunk.get_parent() != null:
				chunk.get_parent().remove_child(chunk)

			if not _pooled_chunks.has(source_scene):
				_pooled_chunks[source_scene] = []

			_pooled_chunks[source_scene].append(chunk)
			return

	chunk.queue_free()


func _find_matching_scene_for_chunk(chunk: Chunk) -> PackedScene:
	if chunk.scene_file_path.is_empty():
		return null

	for scene in chunk_scenes:
		if scene != null and scene.resource_path == chunk.scene_file_path:
			return scene

	return null


func _get_furthest_chunk_end_z() -> float:
	if _active_chunks.is_empty():
		return global_position.z

	var furthest_end_z := INF

	for chunk in _active_chunks:
		if not is_instance_valid(chunk):
			continue

		var end_z := chunk.get_end_position().z
		if end_z < furthest_end_z:
			furthest_end_z = end_z

	return furthest_end_z


func _update_repeat_tracking(scene: PackedScene) -> void:
	if scene == _last_scene:
		_repeat_count += 1
	else:
		_last_scene = scene
		_repeat_count = 1
