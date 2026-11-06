class_name Brace
extends Node2D
## The staff's brace: plant the staff against something and hold. Starts
## when the staff button is pressed with a BracePoint just ahead, and lasts
## while the button is held and the player stays near the point. Slow to
## walk while holding. What bracing does is the point owner's business.

## How far ahead a point can be to start a brace, from the player's centre.
@export var reach: float = 28.0
## How far off the facing line a point can be and still count as aimed at.
@export var aim_half_width: float = 20.0

var _point: BracePoint
var _pole: Line2D = Line2D.new()


func _ready() -> void:
	_pole.width = 3.0
	_pole.default_color = Color(0.8, 0.65, 0.4)
	_pole.points = PackedVector2Array([Vector2.ZERO, Vector2.ZERO])
	_pole.hide()
	add_child(_pole)


func is_busy() -> bool:
	return _point != null


## Starts bracing the nearest point ahead of `facing`. False, and nothing
## happens, if there isn't one.
func try_start(facing: Vector2) -> bool:
	if is_busy():
		return false
	var point: BracePoint = _find_point(facing)
	if point == null:
		return false
	_point = point
	_pole.show()
	point.hold()
	return true


## The point a press would brace right now, or null.
func peek(facing: Vector2) -> BracePoint:
	return null if is_busy() else _find_point(facing)


## Lets go (the button came up, or the player walked off).
func release() -> void:
	if _point != null and is_instance_valid(_point):
		_point.release()
	_point = null
	_pole.hide()


func _physics_process(_delta: float) -> void:
	if _point == null:
		return
	if not is_instance_valid(_point):
		release()
		return
	if global_position.distance_to(_point.global_position) > _point.hold_range:
		release()
		return
	_pole.set_point_position(1, to_local(_point.global_position))


func _find_point(facing: Vector2) -> BracePoint:
	var best: BracePoint = null
	var best_forward: float = INF
	for node: Node in get_tree().get_nodes_in_group(BracePoint.GROUP):
		var point: BracePoint = node as BracePoint
		if point == null or not point.enabled:
			continue
		var offset: Vector2 = point.global_position - global_position
		var forward: float = offset.dot(facing)
		if forward < 0.0 or forward > reach or absf(offset.cross(facing)) > aim_half_width:
			continue
		if forward < best_forward:
			best = point
			best_forward = forward
	return best
