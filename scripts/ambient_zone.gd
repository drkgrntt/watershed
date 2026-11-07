@tool
class_name AmbientZone
extends Node2D
## A rectangle of a room with its own ambient light: lit, dim or dark. It
## has no collision; the room's RoomAmbient asks `contains()` for the player.
## Where zones overlap, the darker one wins.
## @tool so the area shows (and resizes) in the editor.

enum Level { LIT, DIM, DARK }

const GROUP: StringName = &"ambient_zones"

@export var size: Vector2 = Vector2(160, 120):
	set(value):
		size = value
		queue_redraw()
@export var level: Level = Level.DIM:
	set(value):
		level = value
		queue_redraw()


func _ready() -> void:
	if not Engine.is_editor_hint():
		add_to_group(GROUP)


func contains(point: Vector2) -> bool:
	return Rect2(global_position - size * 0.5, size).has_point(point)


# Editor-only outline, so a zone can be found and sized. Hidden in the game.
func _draw() -> void:
	if not Engine.is_editor_hint():
		return
	var shade: float = 1.0 - 0.4 * level
	draw_rect(Rect2(-size * 0.5, size), Color(shade, shade, 0.4, 0.15))
	draw_rect(Rect2(-size * 0.5, size), Color(shade, shade, 0.4, 0.6), false, 1.0)
