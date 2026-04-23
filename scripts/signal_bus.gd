extends Node

signal game_started()
signal game_over()
signal player_collision()
signal close_call()

## Tween the overlay to opaque in the given color.
signal request_fade_in(color: Color, duration: float)
## Tween the overlay to transparent.
signal request_fade_out(duration: float)

signal screen_button_pressed(action: int)
