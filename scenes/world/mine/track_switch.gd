class_name TrackSwitch
extends Node2D
## A track junction with a lever. The main rail runs through (the "stem"
## direction), and a branch leaves it. Strike the lever with the staff to
## flip it: straight, carts carry on; diverted, a cart arriving along the
## stem turns onto the branch. A cart coming back up the branch always
## turns onto the stem, like a real trailing switch.
##
## It only reports: the room listens for `flipped`.

## Emitted after each flip. `diverted` is true when carts now take the branch.
signal flipped(diverted: bool)

## The direction a cart travels when it arrives from the stem side.
@export var stem_direction: Vector2 = Vector2.RIGHT
## The direction a diverted cart leaves in.
@export var branch_direction: Vector2 = Vector2.DOWN
## Starting state. True means carts take the branch.
@export var diverted: bool = false
## How far the lever tips each way. Visual only.
@export_range(0.0, 80.0) var lever_tilt_degrees: float = 35.0
@export var straight_color: Color = Color(0.45, 0.75, 0.45)
@export var diverted_color: Color = Color(0.95, 0.7, 0.25)
## How far the route marker reaches from the junction, in pixels.
@export var marker_length: float = 22.0

# Per cart: the heading it was last routed on. Stops one crossing from
# being routed twice, but is forgotten when the cart leaves or the lever flips.
var _routed: Dictionary = {}
var _tween: Tween

@onready var _sensor: Area2D = $Sensor
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _lever: Node2D = $Lever
@onready var _arm: ColorRect = $Lever/Arm


func _ready() -> void:
	stem_direction = stem_direction.normalized()
	branch_direction = branch_direction.normalized()
	_hurtbox.struck.connect(_on_struck)
	_sensor.body_exited.connect(_on_body_exited)
	_show_state(false)


# Draws the open route on the ground: a bright line from the stem side
# into the junction and out along the chosen exit, with an arrowhead, and a
# faint stub for the exit that is closed. Colour matches the lever. This
# is what tells the player which way a cart coming from the stem will go.
func _draw() -> void:
	var open_exit: Vector2 = branch_direction if diverted else stem_direction
	var closed_exit: Vector2 = stem_direction if diverted else branch_direction
	var color: Color = diverted_color if diverted else straight_color
	var shadow: Color = Color(0.094, 0.078, 0.145)
	draw_line(Vector2.ZERO, closed_exit * marker_length, Color(color, 0.25), 2.0)
	var entry: Vector2 = -stem_direction * marker_length
	var tip: Vector2 = open_exit * marker_length
	for pass_color: Color in [shadow, color]:
		var width: float = 5.0 if pass_color == shadow else 3.0
		draw_polyline(PackedVector2Array([entry, Vector2.ZERO, tip]), pass_color, width)
	var side: Vector2 = open_exit.orthogonal() * 4.0
	var back: Vector2 = open_exit * -5.0
	draw_colored_polygon(PackedVector2Array([tip + open_exit * 5.0, tip + back + side, tip + back - side]), color)


func flip() -> void:
	diverted = not diverted
	_routed.clear()
	_show_state(true)
	flipped.emit(diverted)


func _physics_process(_delta: float) -> void:
	for body: Node2D in _sensor.get_overlapping_bodies():
		var cart: RailCart = body as RailCart
		if cart != null:
			_route(cart)


# Acts when the cart's centre reaches the junction, so the turn happens on
# the spot rather than when its edge first touches the sensor.
func _route(cart: RailCart) -> void:
	var heading: Vector2 = cart.heading()
	if heading == Vector2.ZERO or _routed.get(cart) == heading:
		return
	if (cart.global_position - global_position).dot(heading) < 0.0:
		return
	_routed[cart] = heading
	var out: Vector2 = heading
	if heading.dot(stem_direction) > 0.99 and diverted:
		out = branch_direction
	elif heading.dot(-branch_direction) > 0.99:
		out = -stem_direction
	if out == heading:
		return
	cart.global_position = global_position
	cart.redirect(out)
	_routed[cart] = out


func _on_body_exited(body: Node2D) -> void:
	_routed.erase(body)


func _on_struck(_direction: Vector2, _force: float) -> void:
	flip()


func _show_state(animate: bool) -> void:
	var target: float = deg_to_rad(lever_tilt_degrees if diverted else -lever_tilt_degrees)
	var color: Color = diverted_color if diverted else straight_color
	queue_redraw()
	if _tween:
		_tween.kill()
	if not animate:
		_lever.rotation = target
		_arm.color = color
		return
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_lever, "rotation", target, 0.08)
	_tween.tween_property(_arm, "color", color, 0.08)
