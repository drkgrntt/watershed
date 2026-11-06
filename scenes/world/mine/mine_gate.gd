class_name MineGate
extends StaticBody2D
## A barred gate that blocks the way until opened. It has no idea what
## opens it: the room connects a PressurePlate (or anything else) to
## open() and close(), and the gate reports with signals.

signal opened
signal closed

@export var starts_open: bool = false
## Seconds the bars take to slide away.
@export var slide_time: float = 0.2

var is_open: bool = false
var _tween: Tween

@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _bars: Node2D = $Bars


func _ready() -> void:
	if starts_open:
		_set_open(true, false)


func open() -> void:
	if not is_open:
		_set_open(true, true)
		opened.emit()


func close() -> void:
	if is_open:
		_set_open(false, true)
		closed.emit()


func _set_open(value: bool, animate: bool) -> void:
	is_open = value
	# Deferred: shapes can't be changed while physics is mid-step.
	_collision.set_deferred("disabled", value)
	var alpha: float = 0.15 if value else 1.0
	if _tween:
		_tween.kill()
	if animate:
		_tween = create_tween()
		_tween.tween_property(_bars, "modulate:a", alpha, slide_time)
	else:
		_bars.modulate.a = alpha
