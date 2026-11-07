class_name Hook
extends Node2D
## The staff's own hook tip: a short extension of the staff, about a
## staff-length. It catches a HookPoint just ahead, holds on while the
## thing is dragged toward the player, then lets go. It pulls things, never
## the player. What a pull does is the thing's business (see HookPoint).

enum State { IDLE, REACHING, DRAGGING }

## Points closer than this are left to the strike (its hitbox ends about
## here), so one button can do both: close means swing, further means hook.
@export var min_range: float = 32.0
## The most the staff can reach. Roughly a staff-length.
@export var max_range: float = 72.0
## How far off the facing line a point can be and still count as aimed at.
@export var aim_half_width: float = 16.0
## Seconds for the staff to extend to the point.
@export var fire_time: float = 0.05

var state: State = State.IDLE

var _point: HookPoint
var _elapsed: float = 0.0

@onready var _pole: Line2D = $Pole


func _ready() -> void:
	_pole.hide()


func is_busy() -> bool:
	return state != State.IDLE


## Reaches for the best HookPoint in front of `facing` (a unit vector).
## Returns false, and does nothing, if there isn't one.
func try_fire(facing: Vector2) -> bool:
	if is_busy():
		return false
	var point: HookPoint = _find_point(facing)
	if point == null:
		return false
	_point = point
	_elapsed = 0.0
	state = State.REACHING
	_pole.show()
	_set_pole_end(global_position)
	return true


## The point a press would hook right now, or null. Same pick as
## try_fire, without firing, so the player can show a prompt.
func peek(facing: Vector2) -> HookPoint:
	return null if is_busy() else _find_point(facing)


func _physics_process(delta: float) -> void:
	if state == State.IDLE:
		return
	# The thing can be freed mid-hook (a scene change, a broken prop).
	if not is_instance_valid(_point):
		_release()
		return
	_elapsed += delta
	if state == State.REACHING:
		var progress: float = clampf(_elapsed / fire_time, 0.0, 1.0)
		_set_pole_end(global_position.lerp(_point.global_position, progress))
		if progress >= 1.0:
			state = State.DRAGGING
			_elapsed = 0.0
			_point.hook((global_position - _point.global_position).normalized())
	else:
		# The tip stays on the point as it moves.
		_set_pole_end(_point.global_position)
		if _elapsed >= _point.drag_time:
			_release()


func _release() -> void:
	state = State.IDLE
	_point = null
	_pole.hide()


# Plain geometry instead of physics queries: "forward" is how far ahead
# the point is, "sideways" how far off the facing line. Physics overlaps
# only update after a physics step, which makes a button press unreliable.
func _find_point(facing: Vector2) -> HookPoint:
	var best: HookPoint = null
	var best_forward: float = INF
	for node: Node in get_tree().get_nodes_in_group(HookPoint.GROUP):
		var point: HookPoint = node as HookPoint
		if point == null or not point.enabled:
			continue
		var offset: Vector2 = point.global_position - global_position
		var forward: float = offset.dot(facing)
		var sideways: float = absf(offset.cross(facing))
		var nearest: float = min_range if point.min_range < 0.0 else point.min_range
		if forward < nearest or forward > max_range or sideways > aim_half_width:
			continue
		if forward < best_forward:
			best = point
			best_forward = forward
	return best


func _set_pole_end(world_position: Vector2) -> void:
	_pole.set_point_position(1, to_local(world_position))
