class_name MineLever
extends Node2D
## A lever the staff can strike. Each strike throws it the other way. It
## does not know what it works: the room listens for `switched_on` and
## `switched_off`.

signal switched_on
signal switched_off

@export var tilt_degrees: float = 35.0
@export var on_color: Color = Color(0.95, 0.7, 0.25)
@export var off_color: Color = Color(0.45, 0.75, 0.45)

var is_on: bool = false

var _tween: Tween

@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _arm: Node2D = $Arm
@onready var _bar: ColorRect = $Arm/Bar


func _ready() -> void:
	_hurtbox.struck.connect(_on_struck)
	_show_state(false)


func _on_struck(_direction: Vector2, _force: float) -> void:
	is_on = not is_on
	_show_state(true)
	if is_on:
		switched_on.emit()
	else:
		switched_off.emit()


func _show_state(animate: bool) -> void:
	var angle: float = deg_to_rad(tilt_degrees if is_on else -tilt_degrees)
	_bar.color = on_color if is_on else off_color
	if _tween:
		_tween.kill()
	if animate:
		_tween = create_tween()
		_tween.tween_property(_arm, "rotation", angle, 0.1)
	else:
		_arm.rotation = angle
