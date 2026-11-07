class_name Lantern
extends PointLight2D
## The lantern: a light that fades on and off. Dark rooms use a
## CanvasModulate to dim everything, and this is what pushes it back.
## Bad air changes it: thin air makes the flame flicker and shrink and lean
## toward fresh air; dead air puts it out.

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
## What is left of the light in dead air: a faint glow around the player,
## so a dead pocket is dim rather than black. 0 would be pitch dark.
@export_range(0.0, 1.0) var ember_energy: float = 0.3
@export_range(0.1, 1.0) var ember_scale: float = 0.4
@export_group("Thin air")
## Fraction of the normal light size in thin air.
@export_range(0.2, 1.0) var thin_scale: float = 0.65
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
# Lit when the dead air got to it, so it comes back by itself on leaving.
var _snuffed: bool = false
var _noise: FastNoiseLite = FastNoiseLite.new()
var _time: float = 0.0


func _ready() -> void:
	_base_scale = texture_scale
	is_on = starts_on
	energy = light_energy if is_on else 0.0


func _process(delta: float) -> void:
	_time += delta
	var thin: bool = _air == AirZone.Level.THIN
	var scale_factor: float = 1.0
	if thin:
		scale_factor = thin_scale
	elif _air == AirZone.Level.DEAD:
		scale_factor = ember_scale
	texture_scale = lerpf(texture_scale, _base_scale * scale_factor, 8.0 * delta)
	offset = offset.lerp(_draught * lean_distance if thin else Vector2.ZERO, 8.0 * delta)
	# The fade tween owns `energy` while it runs; the flicker only rides on top.
	if thin and is_on and (_tween == null or not _tween.is_running()):
		var dip: float = (_noise.get_noise_1d(_time * flicker_speed * 20.0) + 1.0) * 0.5
		energy = light_energy * (1.0 - flicker_depth * dip)
	elif is_on and (_tween == null or not _tween.is_running()):
		# Back to a steady flame after leaving thin air.
		energy = lerpf(energy, light_energy, 8.0 * delta)


func toggle() -> void:
	set_on(not is_on)


func set_on(value: bool) -> void:
	# Nothing will light in dead air.
	if value and _air == AirZone.Level.DEAD:
		return
	_snuffed = false
	_switch(value)


## Called by AirSense when the air around the player changes.
func set_air(level: AirZone.Level, draught: Vector2) -> void:
	_air = level
	_draught = draught
	if level == AirZone.Level.DEAD and is_on:
		_snuffed = true
		_switch(false)
	elif level != AirZone.Level.DEAD and _snuffed:
		_snuffed = false
		_switch(true)
	else:
		_switch(is_on)


func _target_energy() -> float:
	if _air == AirZone.Level.DEAD:
		return ember_energy
	return light_energy if is_on else 0.0


func _switch(value: bool) -> void:
	is_on = value
	# Kill the running fade so mashing the key can't leave two tweens
	# fighting over the same property.
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "energy", _target_energy(), fade_time)
	toggled.emit(is_on)
