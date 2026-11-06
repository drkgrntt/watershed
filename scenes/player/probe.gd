class_name Probe
extends Node2D
## The staff's probe: a short tap on whatever is just ahead. It finds the
## nearest ProbePoint in front of the player and taps it. Like the hook,
## the player's one staff button uses it automatically when a ProbePoint is
## in reach, so there is no separate key to learn.

## How far ahead a point can be, measured from the player's centre.
@export var reach: float = 26.0
## How far off the facing line a point can be and still count as aimed at.
@export var aim_half_width: float = 14.0
## Seconds the staff is committed to the tap.
@export var tap_time: float = 0.22

var _time_left: float = 0.0
var _pole: Line2D = Line2D.new()


func _ready() -> void:
	_pole.width = 3.0
	_pole.default_color = Color(0.8, 0.65, 0.4)
	_pole.points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	_pole.hide()
	add_child(_pole)


func is_busy() -> bool:
	return _time_left > 0.0


## Taps the nearest point ahead of `facing`. False, and nothing happens,
## if there isn't one.
func try_probe(facing: Vector2) -> bool:
	if is_busy():
		return false
	var point: ProbePoint = _find_point(facing)
	if point == null:
		return false
	_time_left = tap_time
	_pole.set_point_position(1, to_local(point.global_position))
	_pole.show()
	point.probe()
	return true


## The point a press would tap right now, or null.
func peek(facing: Vector2) -> ProbePoint:
	return null if is_busy() else _find_point(facing)


func _physics_process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		_pole.hide()


func _find_point(facing: Vector2) -> ProbePoint:
	var best: ProbePoint = null
	var best_forward: float = INF
	for node: Node in get_tree().get_nodes_in_group(ProbePoint.GROUP):
		var point: ProbePoint = node as ProbePoint
		if point == null:
			continue
		var offset: Vector2 = point.global_position - global_position
		var forward: float = offset.dot(facing)
		if forward < 0.0 or forward > reach or absf(offset.cross(facing)) > aim_half_width:
			continue
		if forward < best_forward:
			best = point
			best_forward = forward
	return best
