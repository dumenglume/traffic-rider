class_name FlashComponent
extends Component

@export var flash_on_start: bool = true
@export var duration_on: float = 0.5
@export var duration_off: float = 0.5

var _flash_active: bool = false


func _ready() -> void:
	super._ready()
	if flash_on_start:
		start_flash()


func start_flash() -> void:
	if _flash_active:
		return
	_flash_active = true
	_flash_loop()


func stop_flash() -> void:
	_flash_active = false
	target.visible = true


## Flashes for a fixed duration then stops and restores visibility.
func flash_for_duration(duration: float) -> void:
	if _flash_active:
		return
	_flash_active = true
	_flash_loop()
	get_tree().create_timer(duration).timeout.connect(stop_flash, CONNECT_ONE_SHOT)


func _flash_loop() -> void:
	await get_tree().create_timer(duration_on).timeout
	if not _flash_active:
		return
	target.visible = false
	await get_tree().create_timer(duration_off).timeout
	if not _flash_active:
		target.visible = true
		return
	target.visible = true
	_flash_loop()
