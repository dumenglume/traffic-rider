extends Control

const JOYSTICK_RADIUS: float = 80.0
const THUMB_RADIUS: float = 35.0
const BOOST_RADIUS: float = 65.0

var _joy_touch_index: int = -1
var _joy_origin: Vector2
var _joy_value: float = 0.0

var _boost_touch_index: int = -1
var _boost_pos: Vector2
var _boost_active: bool = false


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	var vp := get_viewport_rect().size
	_joy_origin = Vector2(160.0, vp.y - 160.0)
	_boost_pos = Vector2(vp.x - 160.0, vp.y - 160.0)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if event.position.x < get_viewport_rect().size.x * 0.5:
			if _joy_touch_index == -1:
				_joy_touch_index = event.index
				_update_joystick(event.position)
		else:
			if _boost_touch_index == -1:
				_boost_touch_index = event.index
				_boost_active = true
				Input.action_press("boost")
				queue_redraw()
	else:
		if event.index == _joy_touch_index:
			_joy_touch_index = -1
			_joy_value = 0.0
			Input.action_release("move_left")
			Input.action_release("move_right")
			queue_redraw()
		elif event.index == _boost_touch_index:
			_boost_touch_index = -1
			_boost_active = false
			Input.action_release("boost")
			queue_redraw()


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index == _joy_touch_index:
		_update_joystick(event.position)


func _update_joystick(touch_pos: Vector2) -> void:
	var raw_x := touch_pos.x - _joy_origin.x
	_joy_value = clampf(raw_x / JOYSTICK_RADIUS, -1.0, 1.0)

	var strength := absf(_joy_value)
	if _joy_value < -0.05:
		Input.action_press("move_left", strength)
		Input.action_release("move_right")
	elif _joy_value > 0.05:
		Input.action_press("move_right", strength)
		Input.action_release("move_left")
	else:
		Input.action_release("move_left")
		Input.action_release("move_right")

	queue_redraw()


func _draw() -> void:
	# Joystick outer ring + fill
	draw_circle(_joy_origin, JOYSTICK_RADIUS, Color(1, 1, 1, 0.1))
	#draw_arc(_joy_origin, JOYSTICK_RADIUS, 0.0, TAU, 64, Color(1, 1, 1, 0.25), 2.5)

	# Joystick thumb — only offset on X since movement is horizontal only
	var thumb := Vector2(_joy_origin.x + _joy_value * JOYSTICK_RADIUS, _joy_origin.y)
	draw_circle(thumb, THUMB_RADIUS, Color(1, 1, 1, 0.5))
	#draw_arc(thumb, THUMB_RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.5), 2.0)

	# Boost button
	var fill_alpha := 0.25 if _boost_active else 0.1
	var ring_alpha := 0.5 if _boost_active else 0.25
	draw_circle(_boost_pos, BOOST_RADIUS, Color(1.0, 0.5, 0.0, fill_alpha))
	#draw_arc(_boost_pos, BOOST_RADIUS, 0.0, TAU, 64, Color(1.0, 0.75, 0.2, ring_alpha), 2.5)
