extends Node


func spawn_scene(
	scene: PackedScene,
	global_transform: Transform3D,
	parent: Node = null
) -> Node3D:
	if scene == null:
		push_warning("NodeSpawner3D: spawn_scene called with null scene.")
		return null

	var instance := scene.instantiate() as Node3D
	if instance == null:
		push_warning("NodeSpawner3D: scene does not instantiate to Node3D.")
		return null

	var target_parent := _get_target_parent(parent)
	if target_parent == null:
		push_warning("NodeSpawner3D: no valid parent found for spawned scene.")
		instance.queue_free()
		return null

	target_parent.add_child(instance)
	instance.global_transform = global_transform
	return instance


func spawn_scene_at_position(
	scene: PackedScene,
	global_position: Vector3,
	parent: Node = null
) -> Node3D:
	var transform := Transform3D(Basis.IDENTITY, global_position)
	return spawn_scene(scene, transform, parent)


func spawn_scene_from_node(
	scene: PackedScene,
	source_node: Node3D,
	parent: Node = null
) -> Node3D:
	if source_node == null:
		push_warning("NodeSpawner3D: spawn_scene_from_node called with null source_node.")
		return null

	return spawn_scene(scene, source_node.global_transform, parent)


func spawn_existing_node(
	node: Node3D,
	global_transform: Transform3D,
	parent: Node = null
) -> Node3D:
	if node == null:
		push_warning("NodeSpawner3D: spawn_existing_node called with null node.")
		return null

	var target_parent := _get_target_parent(parent)
	if target_parent == null:
		push_warning("NodeSpawner3D: no valid parent found for spawned node.")
		node.queue_free()
		return null

	target_parent.add_child(node)
	node.global_transform = global_transform
	return node


func spawn_existing_node_from_node(
	node: Node3D,
	source_node: Node3D,
	parent: Node = null
) -> Node3D:
	if source_node == null:
		push_warning("NodeSpawner3D: spawn_existing_node_from_node called with null source_node.")
		if node != null:
			node.queue_free()
		return null

	return spawn_existing_node(node, source_node.global_transform, parent)


func _get_target_parent(parent: Node) -> Node:
	if parent != null:
		return parent

	return get_tree().current_scene
