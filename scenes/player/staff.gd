class_name Staff
extends Area2D
## The staff's strike. A swing has three phases: windup (telegraph, no
## hit yet), active (the hitbox is live), recovery (committed, can't
## swing again). The three times are what make a swing feel weighty or
## floaty, so they are all exported.

signal strike_started
signal strike_finished

enum State { IDLE, WINDUP, ACTIVE, RECOVERY }

@export var windup_time: float = 0.06
@export var active_time: float = 0.10
@export var recovery_time: float = 0.12
## Distance from the player's centre to the centre of the hitbox.
@export var reach: float = 18.0
## Speed handed to whatever is struck. How far it flies depends on that
## thing's own friction.
@export var knockback: float = 220.0
## Seconds the whole game freezes on a hit. Tiny, but it is most of why
## a hit feels like it landed.
@export var hit_stop_time: float = 0.06
## Screen shake strength in pixels on a hit. Starts after the hit-stop ends.
@export var hit_shake: float = 2.0
@export var hit_shake_time: float = 0.12
## How far the visible pole sweeps during a swing. Visual only: the
## hitbox does not move, so this can be tuned without changing gameplay.
@export_range(0.0, 180.0) var swing_arc_degrees: float = 100.0

var state: State = State.IDLE

var _direction: Vector2 = Vector2.DOWN
var _time_left: float = 0.0
# A target is struck once per swing, even if it stays inside the hitbox.
var _already_struck: Array[Hurtbox] = []

var _tween: Tween

# The pole hangs off a pivot at the player's centre, so rotating the
# pivot sweeps the pole around the player like a real swing.
@onready var _pivot: Node2D = $Pivot


func _ready() -> void:
	monitoring = false
	_pivot.position = Vector2(-reach, 0.0)
	_pivot.hide()
	area_entered.connect(_on_area_entered)


func is_busy() -> bool:
	return state != State.IDLE


## Starts a swing in `direction`. Returns false if already mid-swing.
func strike(direction: Vector2) -> bool:
	if is_busy():
		return false
	_direction = direction
	position = direction * reach
	rotation = direction.angle()
	_enter(State.WINDUP, windup_time)
	strike_started.emit()
	return true


func _physics_process(delta: float) -> void:
	if state == State.IDLE:
		return
	_time_left -= delta
	if _time_left > 0.0:
		return
	match state:
		State.WINDUP:
			_enter(State.ACTIVE, active_time)
		State.ACTIVE:
			_enter(State.RECOVERY, recovery_time)
		State.RECOVERY:
			_enter(State.IDLE, 0.0)
			strike_finished.emit()


func _enter(new_state: State, duration: float) -> void:
	state = new_state
	_time_left = duration
	monitoring = state == State.ACTIVE
	if state == State.ACTIVE:
		_already_struck.clear()
	_update_visual()


# Placeholder feedback: the pole is held back and dim in windup, sweeps
# through the arc while live, then fades out during recovery. Replaced
# by real animation later.
func _update_visual() -> void:
	if _tween != null:
		_tween.kill()
	var half_arc: float = deg_to_rad(swing_arc_degrees) * 0.5
	match state:
		State.IDLE:
			_pivot.hide()
		State.WINDUP:
			_pivot.show()
			_pivot.rotation = -half_arc
			_pivot.modulate.a = 0.4
		State.ACTIVE:
			_pivot.modulate.a = 1.0
			_tween = create_tween()
			_tween.tween_property(_pivot, "rotation", half_arc, active_time)
		State.RECOVERY:
			_pivot.rotation = half_arc
			_tween = create_tween()
			_tween.tween_property(_pivot, "modulate:a", 0.0, recovery_time)


func _on_area_entered(area: Area2D) -> void:
	var hurtbox: Hurtbox = area as Hurtbox
	if hurtbox == null or hurtbox in _already_struck:
		return
	_already_struck.append(hurtbox)
	hurtbox.receive_strike(_direction, knockback)
	HitStop.freeze(hit_stop_time)
	ScreenShake.shake(hit_shake, hit_shake_time)
