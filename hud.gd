class_name HudController
extends Control

enum SpeedUnit { MPH, KMH }

@export var speed_unit: SpeedUnit = SpeedUnit.MPH

@onready var label_insert_coin: RichTextLabel = %LabelInsertCoin
@onready var label_stopwatch: RichTextLabel = %LabelStopwatch
@onready var label_time: RichTextLabel = %LabelTime
@onready var label_score: RichTextLabel = %LabelScore
@onready var label_speed: RichTextLabel = %LabelSpeed
#@onready var label_lives: RichTextLabel = %LabelLives

@onready var _stopwatch: GameTimer = %StopwatchTimer
@onready var _countdown: GameTimer = %CountdownTimer



func _ready() -> void:
	SignalBus.player_collision.connect(func(): _countdown.add_time(-3.0))
	#SignalBus.close_call.connect(func(): _countdown.add_time(0.1))
	_countdown.countdown_finished.connect(func(): SignalBus.game_over.emit())
	SignalBus.game_over.connect(func(): _stopwatch.pause())
	SignalBus.game_started.connect(_on_game_started)


func _on_game_started() -> void:
	_stopwatch.restart()
	_countdown.restart()


func get_elapsed_time_text() -> String:
	return _stopwatch.get_time_text_mmss_cs()


func _process(_delta: float) -> void:
	label_stopwatch.text = _stopwatch.get_time_text_mmss_cs()
	label_time.text = _countdown.get_time_text_ss()
	label_score.text = str(ScoreManager.score)
	if ScoreManager.combo > 1:
		label_score.text += " PTS" # x%d" % ScoreManager.combo
	if speed_unit == SpeedUnit.MPH:
		label_speed.text = "%d MPH" % int(GameManager.get_mph())
	else:
		label_speed.text = "%d KMH" % int(GameManager.get_kmh())
		
	#if label_lives != null:
		#label_lives.text = str(GameManager.lives)
