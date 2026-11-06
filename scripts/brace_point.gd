class_name BracePoint
extends Node2D
## A spot the staff can brace against, like a sagging beam. While the
## player holds the staff on it, it counts as held up. It has no collision:
## the brace finds points through this group, by geometry.
## It only reports: the owner listens for `braced` and `released`.

signal braced
signal released

const GROUP: StringName = &"brace_points"

@export var enabled: bool = true
## How far the player may move from this point and still keep holding it.
## Long enough to walk through whatever it holds up, short enough that
## walking away lets go.
@export var hold_range: float = 44.0

var is_held: bool = false


func _ready() -> void:
	add_to_group(GROUP)


func hold() -> void:
	if is_held:
		return
	is_held = true
	braced.emit()


func release() -> void:
	if not is_held:
		return
	is_held = false
	released.emit()
