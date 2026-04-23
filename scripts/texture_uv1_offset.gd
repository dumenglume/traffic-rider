extends MeshInstance3D

# Attach to the MeshInstance3D (or wherever)
@export var scroll_speed := Vector2(0.1, 0.0)

var mat: StandardMaterial3D

func _ready():
	mat = get_active_material(0)
	# If needed, duplicate to avoid editing the shared resource:
	mat = mat.duplicate()
	set_surface_override_material(0, mat)

func _process(delta):
	mat.uv1_offset.x += scroll_speed.x * delta
	mat.uv1_offset.y += scroll_speed.y * delta
