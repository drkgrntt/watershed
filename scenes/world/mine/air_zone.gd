@tool
class_name AirZone
extends Node2D
## A patch of air in a room: clean, thin (the lantern flickers) or dead (the
## lantern goes out). It has no collision; whoever cares asks `contains()`,
## like HookPoint and ProbePoint. A vent or shutter changes it with
## set_level(), and the room wires that up.
## @tool so the patch shows (and resizes) in the editor.

## Emitted after the level changes.
signal level_changed(level: Level)

enum Level { CLEAN, THIN, DEAD }

const GROUP: StringName = &"air_zones"

## The area covered, centred on the node.
@export var size: Vector2 = Vector2(160, 120):
	set(value):
		size = value
		queue_redraw()
@export var level: Level = Level.THIN:
	set(value):
		if value == level:
			return
		level = value
		queue_redraw()
		if is_inside_tree() and not Engine.is_editor_hint():
			level_changed.emit(level)
## The way fresh air is, as a unit direction (or zero for none). The
## lantern flame leans this way, which is how a player follows the draught.
@export var draught: Vector2 = Vector2.ZERO:
	set(value):
		draught = value
		queue_redraw()


# The air the zone goes back to when a vent closes: whatever it was in the
# scene. A zone that starts clean has nothing to go back to.
var _fouled_level: Level = Level.CLEAN


func _ready() -> void:
	if not Engine.is_editor_hint():
		_fouled_level = level
		add_to_group(GROUP)


func set_level(new_level: Level) -> void:
	level = new_level


## A vent opened: fresh air.
func clear() -> void:
	level = Level.CLEAN


## A vent closed: back to how it started.
func foul() -> void:
	level = _fouled_level


func contains(point: Vector2) -> bool:
	return Rect2(global_position - size * 0.5, size).has_point(point)


# Greybox look only: a tint by level and arrows along the draught. Real
# signposting (dust, chalk, stillness) comes with art.
func _draw() -> void:
	var tint: Color = Color(0, 0, 0, 0)
	match level:
		Level.THIN:
			tint = Color(0.8, 0.65, 0.3, 0.12)
		Level.DEAD:
			tint = Color(0.15, 0.3, 0.3, 0.35)
	draw_rect(Rect2(-size * 0.5, size), tint)
	if draught == Vector2.ZERO or level == Level.CLEAN:
		return
	var step: float = 40.0
	var across: Vector2 = draught.orthogonal()
	var x: float = -size.x * 0.5 + step * 0.5
	while x < size.x * 0.5:
		var centre: Vector2 = Vector2(x, 0.0)
		draw_line(centre - draught * 6.0 + across * 4.0, centre + draught * 6.0, Color(1, 1, 1, 0.15), 1.0)
		draw_line(centre - draught * 6.0 - across * 4.0, centre + draught * 6.0, Color(1, 1, 1, 0.15), 1.0)
		x += step
