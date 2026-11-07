class_name VentShutter
extends Node2D
## A louvred shutter in a wall or shaft. Closed, the slats are flat; open,
## they turn edge-on and show the dark behind. It does not know what air it
## lets through: the room connects an input (a plate, a lever, a pulled
## ring) to open() and close(), and connects `opened` and `closed` to an
## AirZone's clear() and foul().

signal opened
signal closed

@export var starts_open: bool = false
## How many open() calls must be standing before it opens. 2 makes it an
## "and" of two inputs. Each close() takes one back.
@export var inputs_required: int = 1
@export var size: Vector2 = Vector2(32, 12)
@export var slide_time: float = 0.25

var is_open: bool = false

var _inputs: int = 0
# 0 is closed, 1 is open. Tweened; the slats are drawn from it.
var _openness: float = 0.0:
	set(value):
		_openness = value
		queue_redraw()
var _tween: Tween


func _ready() -> void:
	if starts_open:
		is_open = true
		_openness = 1.0


func open() -> void:
	_inputs += 1
	if _inputs >= inputs_required and not is_open:
		_move(true)
		opened.emit()


func close() -> void:
	_inputs = maxi(_inputs - 1, 0)
	if _inputs < inputs_required and is_open:
		_move(false)
		closed.emit()


func _move(value: bool) -> void:
	is_open = value
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "_openness", 1.0 if value else 0.0, slide_time)


func _draw() -> void:
	var rect: Rect2 = Rect2(-size * 0.5, size)
	draw_rect(rect, Color(0.04, 0.04, 0.06))
	var slats: int = 3
	var pitch: float = size.y / slats
	for i: int in slats:
		var thickness: float = lerpf(pitch - 1.0, 1.0, _openness)
		var y: float = rect.position.y + pitch * (i + 0.5) - thickness * 0.5
		draw_rect(Rect2(rect.position.x, y, size.x, thickness), Color(0.42, 0.34, 0.26))
	draw_rect(rect, Color(0.2, 0.17, 0.15), false, 1.0)
