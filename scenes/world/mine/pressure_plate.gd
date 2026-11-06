class_name PressurePlate
extends Node2D
## A floor plate that a cart can rest on. It counts as pressed only while
## a cart is sitting on it (nearly stopped, centred), so rolling over it
## doesn't count. That is what makes a cart a "moving block" here: park it
## and it holds the plate down.
##
## It only reports: the room listens for `pressed` and `released`.

signal pressed
signal released

## How close a cart's centre must be to the plate's centre, per axis.
@export var activate_radius: float = 6.0
## A cart faster than this (pixels/sec) is rolling over, not resting.
@export var settle_speed: float = 30.0
@export var up_color: Color = Color(0.42, 0.36, 0.3)
@export var down_color: Color = Color(0.95, 0.7, 0.25)

var is_pressed: bool = false

@onready var _sensor: Area2D = $Sensor
@onready var _face: ColorRect = $Face


func _ready() -> void:
	_face.color = up_color


func _physics_process(_delta: float) -> void:
	var now: bool = _cart_resting()
	if now == is_pressed:
		return
	is_pressed = now
	_face.color = down_color if now else up_color
	if now:
		pressed.emit()
	else:
		released.emit()


func _cart_resting() -> bool:
	for body: Node2D in _sensor.get_overlapping_bodies():
		var cart: RailCart = body as RailCart
		if cart == null or cart.actual_speed() > settle_speed:
			continue
		var offset: Vector2 = (cart.global_position - global_position).abs()
		if offset.x <= activate_radius and offset.y <= activate_radius:
			return true
	return false
