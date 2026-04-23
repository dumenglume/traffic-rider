extends Node
class_name GameTimer

signal time_changed(text: String)
signal time_state_changed(running: bool, paused: bool)
signal countdown_finished()

enum TimerMode {
	COUNT_UP,
	COUNT_DOWN,
}

@export var show_milliseconds := true
@export var timer_mode: TimerMode = TimerMode.COUNT_UP
@export var countdown_start_sec := 60.0

var _running := false
var _paused := false
var _time_sec := 0.0
var _last_emit_ms := -1


func _ready() -> void:
	_apply_initial_time()
	_emit_time()


func _process(delta: float) -> void:
	if not _running or _paused:
		return

	match timer_mode:
		TimerMode.COUNT_UP:
			_time_sec += delta

		TimerMode.COUNT_DOWN:
			_time_sec -= delta
			if _time_sec <= 0.0:
				_time_sec = 0.0
				_emit_time()
				_running = false
				_paused = false
				_emit_state()
				countdown_finished.emit()
				return

	var current_ms := int(_time_sec * 1000.0)
	if current_ms != _last_emit_ms:
		_last_emit_ms = current_ms
		_emit_time()


func start() -> void:
	_running = true
	_paused = false
	_emit_state()
	_emit_time()


func restart() -> void:
	_apply_initial_time()
	start()


func pause() -> void:
	if not _running:
		return
	_paused = true
	_emit_state()


func resume() -> void:
	if not _running:
		return
	_paused = false
	_emit_state()


func stop() -> void:
	_running = false
	_paused = false
	_emit_state()


func reset() -> void:
	_apply_initial_time()
	_emit_time()


func set_countdown_time(seconds: float) -> void:
	countdown_start_sec = max(seconds, 0.0)
	if timer_mode == TimerMode.COUNT_DOWN:
		_time_sec = countdown_start_sec
		_emit_time()


func add_time(seconds: float) -> void:
	_time_sec = maxf(0.0, _time_sec + seconds)
	_emit_time()


func get_time_seconds() -> float:
	return _time_sec


func get_time_seconds_int() -> int:
	return int(_time_sec)


func get_time_text() -> String:
	if show_milliseconds:
		return get_time_text_hhmmss_cs()
	else:
		return get_time_text_hhmmss()


func get_time_text_hhmmss() -> String:
	return _format_hhmmss(int(_time_sec))


func get_time_text_hhmmss_cs() -> String:
	return _format_hhmmss_cs(_time_sec)


func get_time_text_mmss() -> String:
	return _format_mmss(int(_time_sec))


func get_time_text_ss() -> String:
	return _format_ss(int(_time_sec))


func get_time_text_ss_cs() -> String:
	return _format_ss_cs(_time_sec)


func get_time_text_mmss_cs() -> String:
	return _format_mmss_cs(_time_sec)


# ------------------------------------------------------------
# Signal handlers
# ------------------------------------------------------------
func on_game_started() -> void:
	restart()


func on_game_ended(_result: int = 0) -> void:
	stop()


func on_game_pause_toggled(paused: bool) -> void:
	if paused:
		pause()
	else:
		resume()


# ------------------------------------------------------------
# Internals
# ------------------------------------------------------------
func _apply_initial_time() -> void:
	match timer_mode:
		TimerMode.COUNT_UP:
			_time_sec = 0.0
		TimerMode.COUNT_DOWN:
			_time_sec = max(countdown_start_sec, 0.0)

	_last_emit_ms = -1


func _emit_time() -> void:
	var time_formatted := get_time_text()
	time_changed.emit(time_formatted)


func _emit_state() -> void:
	time_state_changed.emit(_running, _paused)


static func _format_hhmmss(total_sec: int) -> String:
	var hh := total_sec / 3600
	var mm := (total_sec % 3600) / 60
	var ss := total_sec % 60
	return "%02d:%02d:%02d" % [hh, mm, ss]


static func _format_mmss(total_sec: int) -> String:
	var mm := total_sec / 60
	var ss := total_sec % 60
	return "%02d:%02d" % [mm, ss]


static func _format_ss(total_sec: int) -> String:
	return "%02d" % total_sec


static func _format_hhmmss_ms(total_sec: float) -> String:
	var total_ms := int(total_sec * 1000.0)

	var hh := total_ms / 3600000
	var mm := (total_ms % 3600000) / 60000
	var ss := (total_ms % 60000) / 1000
	var ms := total_ms % 1000

	return "%02d:%02d:%02d:%03d" % [hh, mm, ss, ms]


static func _format_hhmmss_cs(total_sec: float) -> String:
	var total_ms := int(total_sec * 1000.0)

	var hh := total_ms / 3600000
	var mm := (total_ms % 3600000) / 60000
	var ss := (total_ms % 60000) / 1000
	var cs := (total_ms % 1000) / 10

	return "%02d:%02d:%02d:%02d" % [hh, mm, ss, cs]


static func _format_ss_cs(total_sec: float) -> String:
	var total_ms := int(total_sec * 1000.0)
	var ss := total_ms / 1000
	var cs := (total_ms % 1000) / 10
	return "%02d.%02d" % [ss, cs]


static func _format_mmss_cs(total_sec: float) -> String:
	var total_ms := int(total_sec * 1000.0)
	@warning_ignore("integer_division")
	var mm := total_ms / 60000
	@warning_ignore("integer_division")
	var ss := (total_ms % 60000) / 1000
	@warning_ignore("integer_division")
	var cs := (total_ms % 1000) / 10
	return "%02d'%02d'%02d" % [mm, ss, cs]
