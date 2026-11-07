class_name SaggingBeam
extends StaticBody2D
## A beam that has sagged low across a passage, blocking it. Brace it with
## the staff (hold the button facing it) and it lifts clear for as long as
## you hold; let go and it drops again. It never drops onto someone
## standing under it: it waits until the way is clear, so a player who lets
## go mid-passage is not trapped.
##
## It only reports: the room can listen for `lifted` and `dropped`.

signal lifted
signal dropped

@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _point: BracePoint = $BracePoint
@onready var _clear_sensor: Area2D = $ClearSensor
@onready var _visual: Node2D = $Visual

# Set when the brace is let go; the beam drops as soon as nobody is under it.
var _wants_to_drop: bool = false
var _tween: Tween


func _ready() -> void:
	# Just inside the beam's own footprint, so something waiting right up
	# against it (a cart that has stopped at the beam) does not count as "under".
	var sensor_shape: RectangleShape2D = RectangleShape2D.new()
	sensor_shape.size = Vector2(12, 30)
	($ClearSensor/CollisionShape2D as CollisionShape2D).shape = sensor_shape
	_point.braced.connect(_on_braced)
	_point.released.connect(_on_released)


func _physics_process(_delta: float) -> void:
	if _wants_to_drop and _is_clear():
		_wants_to_drop = false
		_collision.set_deferred("disabled", false)
		_fade_to(1.0)
		dropped.emit()


func _is_clear() -> bool:
	for body: Node2D in _clear_sensor.get_overlapping_bodies():
		if body is CharacterBody2D:
			return false
	return true


func _on_braced() -> void:
	_wants_to_drop = false
	_collision.set_deferred("disabled", true)
	_fade_to(0.3)
	lifted.emit()


func _on_released() -> void:
	_wants_to_drop = true


func _fade_to(alpha: float) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_visual, "modulate:a", alpha, 0.15)
