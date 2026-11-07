class_name RoomAmbient
extends CanvasModulate
## The room's ambient light. One per scene (a canvas has one CanvasModulate).
## It is `default_level` everywhere except inside an AmbientZone, so one
## scene of many screens can be lit in places, dim in most, and dark in a
## few. The colour eases between levels, so crossing an edge never snaps.
## The lantern's light is added on top of this.
## Reads the player's position by group; the player knows nothing of it.

## The level outside any zone.
@export var default_level: AmbientZone.Level = AmbientZone.Level.DIM
## Colours multiplied over the whole picture. Mid-value on purpose: dim
## should read as a place, not as a blackout.
@export var lit_color: Color = Color(1.0, 1.0, 1.0)
@export var dim_color: Color = Color(0.5, 0.48, 0.56)
@export var dark_color: Color = Color(0.06, 0.06, 0.12)
## How quickly the colour eases to the new level. Higher is quicker.
@export var ease_speed: float = 4.0

var _player: Node2D


func _ready() -> void:
	color = _color_for(default_level)


func _process(delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as Node2D
		if _player == null:
			return
	color = color.lerp(_color_for(_level_at(_player.global_position)), ease_speed * delta)


func _level_at(point: Vector2) -> AmbientZone.Level:
	var level: AmbientZone.Level = default_level
	var found: bool = false
	for node: Node in get_tree().get_nodes_in_group(AmbientZone.GROUP):
		var zone: AmbientZone = node as AmbientZone
		if zone == null or not zone.contains(point):
			continue
		# Inside a zone its level replaces the default; overlaps go darker.
		if not found or zone.level > level:
			level = zone.level
			found = true
	return level


func _color_for(level: AmbientZone.Level) -> Color:
	match level:
		AmbientZone.Level.LIT:
			return lit_color
		AmbientZone.Level.DARK:
			return dark_color
	return dim_color
