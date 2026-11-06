@tool
class_name Rubble
extends StaticBody2D
## A pile of fallen rock and timber that blocks a way. It does not know
## what drops or clears it: a room connects a TimberProp (or anything else)
## to collapse() and clear(), and the pile reports with signals.
## @tool so the pile shows (and resizes) in the editor.

signal collapsed
signal cleared

## The size of the blocked area, centred on the node.
@export var size: Vector2 = Vector2(16, 32):
	set(value):
		size = value
		_rebuild()
## Whether the way is blocked when the scene loads.
@export var starts_blocked: bool = true
## Seconds for the pile to appear or vanish.
@export var fade_time: float = 0.3
@export var shake: float = 3.0
@export var shake_time: float = 0.25

var is_blocked: bool = false

var _shape: CollisionShape2D
var _chunks: Array[Rect2] = []
var _chunk_shades: Array[float] = []
var _tween: Tween


func _ready() -> void:
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_rebuild()
	is_blocked = starts_blocked
	_apply(false)


func collapse() -> void:
	if is_blocked:
		return
	is_blocked = true
	_apply(true)
	ScreenShake.shake(shake, shake_time)
	collapsed.emit()


func clear() -> void:
	if not is_blocked:
		return
	is_blocked = false
	_apply(true)
	cleared.emit()


func _apply(animate: bool) -> void:
	# Deferred: shapes can't be changed while physics is mid-step.
	if not Engine.is_editor_hint():
		_shape.set_deferred("disabled", not is_blocked)
	var alpha: float = 1.0 if is_blocked else 0.0
	if _tween:
		_tween.kill()
	if animate and not Engine.is_editor_hint():
		_tween = create_tween()
		_tween.tween_property(self, "modulate:a", alpha, fade_time)
	else:
		modulate.a = alpha if not Engine.is_editor_hint() else 1.0


# Chunks are laid out from the size alone, so a given pile always looks
# the same (no flicker between redraws, same in every run).
func _rebuild() -> void:
	if _shape != null:
		(_shape.shape as RectangleShape2D).size = size
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = hash(size)
	_chunks.clear()
	_chunk_shades.clear()
	var count: int = maxi(int(size.x * size.y / 45.0), 3)
	for i: int in count:
		var w: float = rng.randf_range(4.0, 9.0)
		var h: float = rng.randf_range(4.0, 9.0)
		var x: float = rng.randf_range(-size.x * 0.5, size.x * 0.5 - w)
		var y: float = rng.randf_range(-size.y * 0.5, size.y * 0.5 - h)
		_chunks.append(Rect2(x, y, w, h))
		_chunk_shades.append(rng.randf_range(0.28, 0.52))
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(-size * 0.5, size), Color(0.17, 0.15, 0.15))
	for i: int in _chunks.size():
		var shade: float = _chunk_shades[i]
		draw_rect(_chunks[i], Color(shade, shade * 0.92, shade * 0.85))
