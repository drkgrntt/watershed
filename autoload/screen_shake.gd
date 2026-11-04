extends Node
## Short screen shake. There is no camera yet (the camera style is still
## undecided), so with no Camera2D active this nudges the whole 2D canvas
## directly. Once a camera exists, it should read `offset` and apply it
## itself; this script then stops touching the canvas.
## CanvasLayer UI (clock, dialogue box) is not affected either way.

## The current shake displacement, in pixels. Public so a future camera
## can use it.
var offset: Vector2 = Vector2.ZERO

var _strength: float = 0.0
var _duration: float = 0.0
var _time_left: float = 0.0


## Shakes for `duration` seconds, fading out. Overlapping shakes keep
## the stronger one rather than stacking into something violent.
func shake(strength: float, duration: float = 0.12) -> void:
	_strength = maxf(strength, _strength if _time_left > 0.0 else 0.0)
	_duration = maxf(duration, 0.001)
	_time_left = _duration


# Uses scaled delta on purpose: during a hit-stop freeze, time is stopped,
# so the shake starts when the freeze ends. Freeze, then shake.
func _process(delta: float) -> void:
	if _time_left <= 0.0:
		if offset != Vector2.ZERO:
			offset = Vector2.ZERO
			_apply()
		return
	_time_left -= delta
	var falloff: float = clampf(_time_left / _duration, 0.0, 1.0)
	# Whole pixels only, so the picture shakes without going blurry.
	offset = (Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _strength * falloff).round()
	_apply()


func _apply() -> void:
	var viewport: Viewport = get_viewport()
	if viewport.get_camera_2d() == null:
		viewport.canvas_transform = Transform2D(0.0, offset)
