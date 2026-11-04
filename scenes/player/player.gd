class_name Player
extends CharacterBody2D
## Top-down player movement with acceleration and deceleration.
## Movement is the first thing the game is judged on, so these values
## are all exported for tuning while the game is running.

## Top speed in pixels per second.
@export var max_speed: float = 110.0
## How quickly the player reaches top speed (pixels/sec squared).
@export var acceleration: float = 900.0
## How quickly the player stops when no input is held (pixels/sec squared).
## Kept separate from acceleration so a snappy stop doesn't need a slow start.
@export var deceleration: float = 1100.0


## Temporary: resting will move to benches, campfires and beds. Until
## those exist, the rest key skips time from anywhere.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rest"):
		GameClock.rest()


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	var rate: float = acceleration if direction != Vector2.ZERO else deceleration
	velocity = velocity.move_toward(direction * max_speed, rate * delta)
	move_and_slide()
