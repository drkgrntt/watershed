class_name VentPull
extends Node2D
## A ring on a chain that the staff's hook can catch. One pull and it stays
## down, and the room hears about it with `pulled`. It does not know what
## it opens.

signal pulled

## How far the ring drops once pulled (pixels).
@export var drop_distance: float = 8.0

var _pulled: bool = false
var _drop: float = 0.0:
	set(value):
		_drop = value
		queue_redraw()

@onready var _point: HookPoint = $HookPoint


func _ready() -> void:
	_point.hooked.connect(_on_hooked)


func _on_hooked(_toward: Vector2) -> void:
	if _pulled:
		return
	_pulled = true
	# The hook holds on for drag_time; the ring drops over the same span.
	_point.enabled = false
	create_tween().tween_property(self, "_drop", drop_distance, _point.drag_time)
	pulled.emit()


func _draw() -> void:
	var colour: Color = Color(0.7, 0.62, 0.45) if not _pulled else Color(0.5, 0.45, 0.36)
	draw_line(Vector2(0, -16), Vector2(0, _drop - 4.0), Color(0.3, 0.27, 0.25), 1.0)
	draw_arc(Vector2(0, _drop), 4.0, 0.0, TAU, 14, colour, 2.0)
