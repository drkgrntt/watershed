class_name StaffPrompt
extends Node2D
## The "J will do something special here" icon. Like InteractPrompt, but
## for the staff: a small amber glyph that bobs over the one target the
## staff button would act on right now. Which glyph says which verb:
## a hook for the hook, rings for the probe, an arrow lifting a bar for
## the brace. Drawn in code, so a real icon can replace it later.
## The player decides the target (same pick as the button press); this
## only draws it.

enum Kind { NONE, HOOK, PROBE, BRACE }

const OUTLINE: Color = Color(0.094, 0.078, 0.145)
const FILL: Color = Color(0.95, 0.7, 0.25)

## Height above the target, in pixels.
@export var rise: float = 16.0
## How far the glyph bobs, and how fast.
@export var bob_height: float = 2.0
@export var bob_speed: float = 5.0

var _target: Node2D
var _kind: Kind = Kind.NONE
var _time: float = 0.0


func _ready() -> void:
	top_level = true
	z_index = 100
	hide()


func set_target(target: Node2D, kind: Kind) -> void:
	_target = target
	if _kind != kind:
		_kind = kind
		queue_redraw()
	visible = target != null and kind != Kind.NONE


func _process(delta: float) -> void:
	if not visible:
		return
	if not is_instance_valid(_target):
		hide()
		return
	_time += delta
	# Whole pixels only, like the interact arrow, so it doesn't shimmer.
	var bob: float = roundf(sin(_time * bob_speed) * bob_height)
	global_position = (_target.global_position + Vector2(0.0, -rise + bob)).round()


func _draw() -> void:
	# Outline first (wider), then the fill on top, so it reads on any floor.
	for pass_index: int in 2:
		var color: Color = OUTLINE if pass_index == 0 else FILL
		var width: float = 4.0 if pass_index == 0 else 2.0
		match _kind:
			Kind.HOOK:
				draw_arc(Vector2(0, 1), 4.0, -PI * 0.1, PI * 1.1, 12, color, width)
				draw_line(Vector2(4, 0), Vector2(4, -5), color, width)
			Kind.PROBE:
				draw_circle(Vector2.ZERO, 1.5 if pass_index == 1 else 2.5, color)
				draw_arc(Vector2.ZERO, 5.0, -PI * 0.75, -PI * 0.25, 8, color, width)
				draw_arc(Vector2.ZERO, 5.0, PI * 0.25, PI * 0.75, 8, color, width)
			Kind.BRACE:
				draw_line(Vector2(-5, 2), Vector2(5, 2), color, width)
				draw_polyline(PackedVector2Array([Vector2(-3, -1), Vector2(0, -4), Vector2(3, -1)]), color, width)
