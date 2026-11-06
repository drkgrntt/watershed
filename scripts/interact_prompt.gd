class_name InteractPrompt
extends Node2D
## The small bobbing arrow that floats over whatever the player can
## interact with right now. It is drawn in code (no art needed yet) and
## only follows a target it is given; the player decides which one.
## Think of it as a tooltip that tracks an element.

const SIZE: float = 4.0
const BOB_HEIGHT: float = 1.5
const BOB_RATE: float = 6.0

var _target: Interactable
var _time: float = 0.0


func _ready() -> void:
	# World coordinates, so it isn't dragged around by the player's hop,
	# and drawn above everything else in the world.
	top_level = true
	z_index = 100
	hide()


## Pass null to hide the prompt.
func set_target(target: Interactable) -> void:
	_target = target
	visible = target != null
	_follow_target()


func _process(delta: float) -> void:
	_time += delta
	_follow_target()


func _follow_target() -> void:
	if _target == null:
		return
	# Whole pixels only, so the arrow stays crisp while it bobs.
	var bob: float = floorf(sin(_time * BOB_RATE) * BOB_HEIGHT)
	global_position = (_target.global_position + _target.prompt_offset + Vector2(0.0, bob)).round()


# A down-pointing arrow: dark outline first so it reads on any ground.
func _draw() -> void:
	var outline: PackedVector2Array = _arrow(SIZE + 1.0)
	var fill: PackedVector2Array = _arrow(SIZE)
	draw_colored_polygon(outline, Color(0.094, 0.078, 0.145, 1.0))
	draw_colored_polygon(fill, Color(1.0, 1.0, 1.0, 1.0))


func _arrow(half: float) -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(-half, -half * 0.8),
		Vector2(half, -half * 0.8),
		Vector2(0.0, half * 0.8),
	])
