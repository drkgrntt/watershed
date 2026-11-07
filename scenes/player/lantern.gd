class_name Lantern
extends PointLight2D
## The lantern: a light that fades on and off. Dark rooms use a
## CanvasModulate to dim everything, and this is what pushes it back.
## Bad air changes it: thin air makes the flame flicker and shrink and lean
## toward fresh air; dead air makes it small and low. It never goes out.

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
@export_group("Dead air")
## Size and brightness in dead air, as fractions of normal. Low but never
## zero: dead air costs reach, not the whole light.
@export_range(0.1, 1.0) var dead_scale: float = 0.45
@export_range(0.0, 1.0) var dead_energy: float = 0.6
@export_group("Thin air")
## Fraction of the normal light size in thin air.
@export_range(0.2, 1.0) var thin_scale: float = 0.7
## How deep the flicker dips (0 is steady) and how fast it runs.
@export_range(0.0, 1.0) var flicker_depth: float = 0.35
@export var flicker_speed: float = 9.0
## How far (pixels) the light leans toward the draught.
@export var lean_distance: float = 8.0

var is_on: bool = false

var _tween: Tween
var _base_scale: float = 1.0
var _air: AirZone.Level = AirZone.Level.CLEAN
var _draught: Vector2 = Vector2.ZERO
var _noise: FastNoiseLite = FastNoiseLite.new()
var _time: float = 0.0


func _ready() -> void:
	_base_scale = texture_scale
	is_on = starts_on
	energy = light_energy if is_on else 0.0


func _process(delta: float) -> void:
	_time += delta
	var thin: bool = _air == AirZone.Level.THIN
	var dead: bool = _air == AirZone.Level.DEAD
	var scale_factor: float = 1.0
	if thin:
		scale_factor = thin_scale
	elif dead:
		scale_factor = dead_scale
	texture_scale = lerpf(texture_scale, _base_scale * scale_factor, 8.0 * delta)
	offset = offset.lerp(_draught * lean_distance if (thin or dead) else Vector2.ZERO, 8.0 * delta)
	# The fade tween owns `energy` while it runs; the flicker only rides on top.
	if not is_on or (_tween != null and _tween.is_running()):
		return
	var base: float = _target_energy()
	if thin or dead:
		var dip: float = (_noise.get_noise_1d(_time * flicker_speed * 20.0) + 1.0) * 0.5
		energy = base * (1.0 - flicker_depth * dip)
	else:
		# Back to a steady flame after leaving bad air.
		energy = lerpf(energy, base, 8.0 * delta)


func toggle() -> void:
	set_on(not is_on)


func set_on(value: bool) -> void:
	_switch(value)


## Called by AirSense when the air around the player changes.
func set_air(level: AirZone.Level, draught: Vector2) -> void:
	_air = level
	_draught = draught
	_switch(is_on)


func _target_energy() -> float:
	if not is_on:
		return 0.0
	if _air == AirZone.Level.DEAD:
		return light_energy * dead_energy
	return light_energy


func _switch(value: bool) -> void:
	is_on = value
	# Kill the running fade so mashing the key can't leave two tweens
	# fighting over the same property.
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "energy", _target_energy(), fade_time)
	toggled.emit(is_on)
