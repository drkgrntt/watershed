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
## Fraction of top speed while using the staff (swinging or hooking).
## Committing to an action makes it matter; zero would feel like being
## rooted to the spot.
@export_range(0.0, 1.0) var strike_move_factor: float = 0.3

# Cardinal only, like A Link to the Past: easy to read, and it makes
# the strike direction predictable.
var _facing: Vector2 = Vector2.DOWN

@onready var _interact_sensor: Area2D = $InteractSensor
@onready var _lantern: Lantern = $Lantern
@onready var _staff: Staff = $Staff
@onready var _hook: Hook = $Hook
@onready var _facing_marker: Polygon2D = $FacingMarker
@onready var _dust: CPUParticles2D = $DustPuffs

# Dust only appears above this speed, so a nudge or a stop doesn't puff.
const DUST_MIN_SPEED: float = 20.0
# Distance from the player's centre to the facing marker.
const MARKER_DISTANCE: float = 12.0


## Temporary: resting will move to benches, campfires and beds. Until
## those exist, the rest key skips time from anywhere.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rest"):
		GameClock.rest()
	elif event.is_action_pressed("tool"):
		# The lantern is the only tool so far. A selected-tool slot comes
		# with the sling.
		_lantern.toggle()
	elif event.is_action_pressed("staff"):
		_use_staff()
	elif event.is_action_pressed("interact") and _try_interact():
		# Stop the same press from also reaching the dialogue box.
		get_viewport().set_input_as_handled()


func _physics_process(delta: float) -> void:
	var direction: Vector2 = Input.get_vector(
		"move_left", "move_right", "move_up", "move_down"
	)
	var using_staff: bool = _is_using_staff()
	# The facing is locked during a swing so the hitbox can't be steered.
	if not using_staff:
		_update_facing(direction)
	var speed: float = max_speed * (strike_move_factor if using_staff else 1.0)
	var rate: float = acceleration if direction != Vector2.ZERO else deceleration
	velocity = velocity.move_toward(direction * speed, rate * delta)
	move_and_slide()
	_update_feedback(using_staff)


# Shape-only stand-ins for animation: a marker showing facing, and dust
# while moving at pace.
func _update_feedback(using_staff: bool) -> void:
	_facing_marker.position = _facing * MARKER_DISTANCE
	_facing_marker.rotation = _facing.angle()
	_dust.emitting = not using_staff and velocity.length() > DUST_MIN_SPEED


func _is_using_staff() -> bool:
	return _staff.is_busy() or _hook.is_busy()


func _update_facing(direction: Vector2) -> void:
	# On an exact diagonal, keep the current facing instead of flipping.
	if absf(direction.x) > absf(direction.y):
		_facing = Vector2(signf(direction.x), 0.0)
	elif absf(direction.y) > absf(direction.x):
		_facing = Vector2(0.0, signf(direction.y))


## Interacts with the nearest Interactable in reach. Returns whether
## anything was there, so the caller knows if the press was used.
func _try_interact() -> bool:
	var nearest: Interactable = null
	var nearest_distance: float = INF
	for area: Area2D in _interact_sensor.get_overlapping_areas():
		var interactable: Interactable = area as Interactable
		if interactable == null:
			continue
		var distance: float = global_position.distance_squared_to(interactable.global_position)
		if distance < nearest_distance:
			nearest = interactable
			nearest_distance = distance
	if nearest == null:
		return false
	nearest.interact()
	return true


## One button, two verbs. Something hookable lined up just beyond strike
## reach means hook; anything else means swing. Ignored mid-action.
func _use_staff() -> void:
	if _is_using_staff():
		return
	if not _hook.try_fire(_facing):
		_staff.strike(_facing)
