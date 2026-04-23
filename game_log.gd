class_name GameLog
extends Control

const THEME_DEFAULT = preload("uid://etaac6p0rbj8")

@export var max_entries: int = 5
@export var entry_duration: float = 1.0
@export var fade_duration: float = 0.5
@export var line_height: float = 48.0

var _labels: Array[Label] = []
var _tweens: Array[Tween] = []
var _head: int = 0

func _ready() -> void:
	for i in max_entries:
		var label := Label.new()
		label.theme = THEME_DEFAULT
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.anchor_left = 0.0
		label.anchor_right = 1.0
		label.anchor_top = 0.0
		label.anchor_bottom = 0.0
		label.offset_left = 0.0
		label.offset_right = 0.0
		label.modulate.a = 0.0
		add_child(label)
		_labels.append(label)
		_tweens.append(null)

	SignalBus.close_call.connect(_on_close_call)
	SignalBus.player_collision.connect(func(): push("Hit -3 sec", Color(1.0, 0.0, 0.157, 0.753)))
	#SignalBus.game_over.connect(func(): push("Game Over", Color.WHITE))


func push(text: String, color: Color = Color.WHITE) -> void:
	var label := _labels[_head]

	if _tweens[_head] and _tweens[_head].is_valid():
		_tweens[_head].kill()

	label.text = text
	label.modulate = color
	label.modulate.a = 1.0

	var tween := create_tween()
	_tweens[_head] = tween
	tween.tween_interval(entry_duration)
	tween.tween_property(label, "modulate:a", 0.0, fade_duration)

	_head = (_head + 1) % max_entries
	_reposition()


func _reposition() -> void:
	for p in max_entries:
		var idx := (_head - 1 - p + max_entries) % max_entries
		_labels[idx].offset_top = p * line_height
		_labels[idx].offset_bottom = p * line_height + line_height


func _on_close_call() -> void:
	# ScoreManager has already incremented combo by the time this runs.
	# combo - 1 is the multiplier that was actually applied.
	var multiplier := ScoreManager.combo - 1
	var pts := ScoreManager.CLOSE_CALL_BASE * multiplier
	#var text := "+%d" % pts if multiplier <= 1 else "+%d  x%d" % [pts, multiplier]
	var text := "+%d PTS" % pts
	push(text, Color(0.251, 0.902, 0.2, 0.753))
