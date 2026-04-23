class_name TrafficManager
extends Node3D

@export var vehicle_types: Array[VehicleData] = []

## Probability [0..1] that each non-gap lane fills per cluster.
@export_range(0.0, 1.0) var density: float = 0.7
## Road units between spawn clusters. Lower = denser traffic.
@export var spawn_interval: float = 20.0
@export var spawn_lookahead: float = 200.0
@export var cleanup_distance: float = 30.0
## X positions of each lane. Must have at least 2.
@export var lane_positions: Array[float] = [-1.5, 0.0, 1.5]

@onready var _player: CharacterBody3D = %Player

var _active_vehicles: Array[Node3D] = []


func _ready() -> void:
	if lane_positions.size() < 2:
		push_error("TrafficManager: lane_positions must have at least 2 entries.")
		return

	if vehicle_types.is_empty():
		push_warning("TrafficManager: no vehicle_types assigned.")

	_spawn_ahead_if_needed()


func _process(delta: float) -> void:
	_move_vehicles(delta)
	_spawn_ahead_if_needed()
	_cleanup_old_vehicles()


func _move_vehicles(delta: float) -> void:
	for v in _active_vehicles:
		if is_instance_valid(v):
			v.global_position.z += (GameManager.scroll_speed + (v as Vehicle).relative_speed) * delta


func _spawn_ahead_if_needed() -> void:
	var player_z := _player.global_position.z
	var furthest_z := _get_furthest_vehicle_z()

	while furthest_z > player_z - spawn_lookahead:
		furthest_z -= spawn_interval
		_spawn_cluster(furthest_z)


func _get_furthest_vehicle_z() -> float:
	if _active_vehicles.is_empty():
		return _player.global_position.z
	var min_z := INF
	for v in _active_vehicles:
		if is_instance_valid(v):
			min_z = minf(min_z, v.global_position.z)
	return min_z if not is_inf(min_z) else _player.global_position.z


func _spawn_cluster(z: float) -> void:
	if vehicle_types.is_empty():
		return

	var num_lanes := lane_positions.size()
	# One lane is always left open so the player always has a path through.
	var gap_lane := randi() % num_lanes

	for lane_idx in range(num_lanes):
		if lane_idx == gap_lane:
			continue
		if randf() > density:
			continue
		_spawn_vehicle(lane_positions[lane_idx], z)


func _spawn_vehicle(x: float, z: float) -> void:
	var data: VehicleData = vehicle_types[randi() % vehicle_types.size()]
	if data == null or data.scene == null:
		return

	var vehicle := data.scene.instantiate() as Vehicle
	if vehicle == null:
		return

	vehicle.relative_speed = randf_range(data.min_speed, data.max_speed)
	if not data.textures.is_empty():
		vehicle.apply_texture(data.textures[randi() % data.textures.size()])
	add_child(vehicle)
	vehicle.global_position = Vector3(x, 0.0, z)
	_active_vehicles.append(vehicle)


func _cleanup_old_vehicles() -> void:
	var player_z := _player.global_position.z
	var survivors: Array[Node3D] = []

	for v in _active_vehicles:
		if not is_instance_valid(v):
			continue
		if v.global_position.z > player_z + cleanup_distance:
			v.queue_free()
		else:
			survivors.append(v)

	_active_vehicles = survivors
