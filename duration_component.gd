class_name DurationComponent extends Component

@export var duration: float = 1.0
@export var hide_only: bool = false


func _ready() -> void:
	super._ready()
	
	await get_tree().create_timer(duration).timeout

	if hide_only:
		target.visible = false
		return
	else:
		target.queue_free()
		return
