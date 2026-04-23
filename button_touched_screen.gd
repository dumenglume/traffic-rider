class_name ButtonTouchedScreen extends TextureButton

enum Action { START_GAME, RESTART_GAME }

@export var action: Action = Action.START_GAME


func _pressed() -> void:
	SignalBus.screen_button_pressed.emit(action)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		SignalBus.screen_button_pressed.emit(action)
		accept_event()
