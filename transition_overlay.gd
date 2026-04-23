class_name TransitionOverlay
extends ColorRect

signal covered
signal revealed

@export var default_duration: float = 0.75

var _tween: Tween


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE

	SignalBus.request_fade_in.connect(cover)
	SignalBus.request_fade_out.connect(reveal)
	SignalBus.game_over.connect(func(): cover(Color.WHITE, default_duration))

	# Reveal on game start: begin fully white, fade to transparent.
	color = Color.BLACK
	modulate.a = 1.0
	reveal(default_duration)


## Tween the overlay to fully opaque in the given color, blocking further input.
func cover(target_color: Color = Color.WHITE, duration: float = -1.0) -> void:
	var dur := default_duration if duration < 0.0 else duration
	color = target_color
	mouse_filter = MOUSE_FILTER_STOP
	_run_tween(1.0, dur)


## Tween the overlay to fully transparent.
func reveal(duration: float = -1.0) -> void:
	var dur := default_duration if duration < 0.0 else duration
	_run_tween(0.0, dur, true)


func _run_tween(target_alpha: float, duration: float, release_input: bool = false) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", target_alpha, duration) \
		.set_ease(Tween.EASE_IN_OUT) \
		.set_trans(Tween.TRANS_SINE)
	if release_input:
		_tween.tween_callback(func():
			mouse_filter = MOUSE_FILTER_IGNORE
			revealed.emit())
	else:
		_tween.tween_callback(func(): covered.emit())
