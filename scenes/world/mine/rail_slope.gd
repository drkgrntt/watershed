@tool
class_name RailSlope
extends Area2D
## A stretch of track that runs downhill. Any cart on it is pulled in the
## downhill direction every frame. The pull is compared with the cart's
## rolling friction: a gentle slope (pull below friction) holds a parked
## cart still, a steep one lets it run away. Going uphill means pushing,
## riding or striking against the pull.
##
## It only acts on carts through RailCart.apply_pull(); carts know nothing
## about slopes. Drawn as animated chevrons pointing downhill (a top-down
## view has no other way to show a slope) and a tint that darkens toward
## the low end. It is a @tool so the zone shows in the editor.

## The zone's size in pixels, centred on the node.
@export var size: Vector2 = Vector2(96, 48):
	set(value):
		size = value
		_rebuild()
## Which way is downhill. Meant to be along the rail it lies on.
@export var downhill: Vector2 = Vector2.RIGHT:
	set(value):
		downhill = value.normalized()
		queue_redraw()
## Pull in pixels/sec squared. Compare with the cart's `roll_friction`.
@export var pull: float = 90.0
## How fast the chevrons slide downhill, and how far apart they are.
@export var chevron_speed: float = 24.0
@export var chevron_spacing: float = 16.0
@export var color: Color = Color(0.95, 0.7, 0.25)

var _shape: CollisionShape2D
var _phase: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	_shape = CollisionShape2D.new()
	_shape.shape = RectangleShape2D.new()
	add_child(_shape)
	_rebuild()


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for body: Node2D in get_overlapping_bodies():
		var cart: RailCart = body as RailCart
		if cart != null:
			cart.apply_pull(downhill * pull)


func _process(delta: float) -> void:
	_phase = fmod(_phase + chevron_speed * delta, chevron_spacing)
	queue_redraw()


func _rebuild() -> void:
	if _shape != null:
		(_shape.shape as RectangleShape2D).size = size
	queue_redraw()


# Half the zone's length along `downhill` (and across it). Assumes the
# slope is axis-aligned, like the rails.
func _half_extent(direction: Vector2) -> float:
	return absf(direction.x) * size.x * 0.5 + absf(direction.y) * size.y * 0.5


func _draw() -> void:
	var along: float = _half_extent(downhill)
	var across_dir: Vector2 = downhill.orthogonal()
	var across: float = _half_extent(across_dir)
	_draw_tint(along, across, across_dir)
	var half_width: float = minf(across * 0.5, 8.0)
	var s: float = -along + _phase
	while s < along:
		var fade: float = clampf(minf(s + along, along - s) / 10.0, 0.0, 1.0)
		var centre: Vector2 = downhill * s
		var points: PackedVector2Array = PackedVector2Array([
			centre + across_dir * half_width - downhill * 4.0,
			centre + downhill * 3.0,
			centre - across_dir * half_width - downhill * 4.0,
		])
		draw_polyline(points, Color(color, 0.9 * fade), 2.0)
		s += chevron_spacing


# Clear at the high end, darker at the low end: the floor "falls away".
func _draw_tint(along: float, across: float, across_dir: Vector2) -> void:
	var corners: PackedVector2Array = PackedVector2Array([
		downhill * -along + across_dir * across,
		downhill * along + across_dir * across,
		downhill * along - across_dir * across,
		downhill * -along - across_dir * across,
	])
	var colors: PackedColorArray = PackedColorArray([
		Color(0, 0, 0, 0.0), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.3), Color(0, 0, 0, 0.0),
	])
	draw_polygon(corners, colors)
