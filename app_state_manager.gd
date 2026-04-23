class_name AppStateManager
extends Node

enum AppState { TITLE, GAMEPLAY, RESULTS }
enum GameState { INTRO, PLAYING }

var app_state: AppState = AppState.TITLE
var game_state: GameState = GameState.INTRO

@export var title_canvas: CanvasLayer
@export var game_canvas: CanvasLayer
@export var results_canvas: CanvasLayer
@export var onscreen_canvas: CanvasLayer
@export var overlay: TransitionOverlay
@export var transition_hold_duration: float = 0.0
@export var hud: HudController
@export var result_label_score: Label
@export var result_label_time: Label


func _ready() -> void:
	SignalBus.game_over.connect(_on_game_over)
	SignalBus.screen_button_pressed.connect(_on_screen_button_pressed)

	title_canvas.visible = true
	game_canvas.visible = false
	results_canvas.visible = false
	onscreen_canvas.visible = false


func _on_screen_button_pressed(action: int) -> void:
	match action:
		ButtonTouchedScreen.Action.START_GAME, ButtonTouchedScreen.Action.RESTART_GAME:
			_transition_to_gameplay()


func _transition_to_gameplay() -> void:
	overlay.cover(Color.WHITE)
	await overlay.covered
	if transition_hold_duration > 0.0:
		await get_tree().create_timer(transition_hold_duration).timeout

	title_canvas.visible = false
	results_canvas.visible = false
	game_canvas.visible = true
	onscreen_canvas.visible = true
	game_state = GameState.INTRO
	app_state = AppState.GAMEPLAY

	game_state = GameState.PLAYING
	SignalBus.game_started.emit()

	overlay.reveal()
	await overlay.revealed


func _on_game_over() -> void:
	await overlay.covered
	if transition_hold_duration > 0.0:
		await get_tree().create_timer(transition_hold_duration).timeout

	var score_text := str(ScoreManager.score)
	var time_text := hud.get_elapsed_time_text() if hud != null else ""
	if result_label_score != null:
		result_label_score.text = score_text
	if result_label_time != null:
		result_label_time.text = time_text

	GameManager.scroll_speed = 0.0
	game_canvas.visible = false
	onscreen_canvas.visible = false
	results_canvas.visible = true
	app_state = AppState.RESULTS

	overlay.reveal()
