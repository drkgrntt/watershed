class_name ProbePoint
extends Node2D
## A spot on a wall or floor that the staff's probe can tap. It has no
## collision: the probe finds points through this group, by geometry, just
## like HookPoint. Tapping gives a sound in the real game; here it gives a
## ring (grey for solid rock, amber doubled rings for hollow) and a mark
## that stays once a hollow spot has been found.
## It only reports: the owner listens for `probed` and `found`.

## Emitted on every tap. `is_hollow` is what the tap revealed.
signal probed(is_hollow: bool)
## Emitted once, the first time a hollow spot is tapped.
signal found

const GROUP: StringName = &"probe_points"

## Whether there is a space behind this spot (a sealed passage).
@export var hollow: bool = false
@export var solid_color: Color = Color(0.7, 0.7, 0.75)
@export var hollow_color: Color = Color(0.95, 0.7, 0.25)

var _ring: float = 0.0
## Whether a hollow spot has been found here (so a prompt can stop
## inviting taps at it).
var is_found: bool = false
var _tween: Tween


func _ready() -> void:
	add_to_group(GROUP)


func probe() -> void:
	probed.emit(hollow)
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_set_ring, 0.0, 1.0, 0.4)
	if hollow and not is_found:
		is_found = true
		found.emit()


func _set_ring(value: float) -> void:
	_ring = value
	queue_redraw()


func _draw() -> void:
	var color: Color = hollow_color if hollow else solid_color
	if _ring > 0.0 and _ring < 1.0:
		var rings: int = 2 if hollow else 1
		for i: int in rings:
			var progress: float = clampf(_ring - 0.25 * i, 0.0, 1.0)
			if progress > 0.0:
				draw_arc(Vector2.ZERO, 3.0 + progress * 10.0, 0.0, TAU, 20, Color(color, 1.0 - progress), 1.5)
	if is_found:
		draw_line(Vector2(-3, -3), Vector2(3, 3), hollow_color, 2.0)
		draw_line(Vector2(-3, 3), Vector2(3, -3), hollow_color, 2.0)
	else:
		# A surveyor's chalk tick: faint, the same on solid and hollow spots,
		# so it says "look here" without saying what's behind it.
		var chalk: Color = Color(0.9, 0.9, 0.85, 0.45)
		draw_line(Vector2(-3, 2), Vector2(-1, -3), chalk, 1.0)
		draw_line(Vector2(0, 2), Vector2(2, -3), chalk, 1.0)
