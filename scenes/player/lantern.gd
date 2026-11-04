class_name Lantern
extends PointLight2D
## The lantern: a light that fades on and off. Dark rooms use a
## CanvasModulate to dim everything, and this is what pushes it back.

## Emitted after the lantern switches, with its new state.
signal toggled(is_on: bool)

## Whether it is lit when the scene loads. Off by default so a dark room
## is seen dark first, then solved with the key.
@export var starts_on: bool = false
## Brightness when lit. Used instead of the built-in `energy`, which this
## script drives itself so it can fade.
@export var light_energy: float = 1.0
## Seconds to fade between lit and dark. A hard cut feels cheap.
@export var fade_time: float = 0.15

var is_on: bool = false

var _tween: Tween


func _ready() -> void:
	is_on = starts_on
	energy = light_energy if is_on else 0.0


func toggle() -> void:
	set_on(not is_on)


func set_on(value: bool) -> void:
	is_on = value
	# Kill the running fade so mashing the key can't leave two tweens
	# fighting over the same property.
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "energy", light_energy if is_on else 0.0, fade_time)
	toggled.emit(is_on)
