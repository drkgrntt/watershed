class_name RottenBarricade
extends StaticBody2D
## Rotten boards across a passage. The staff can't break them and the
## player can't walk through: only a cart arriving fast enough smashes
## them, so the player has to get a cart rolling and aim it.
##
## It only reports: the room listens for `broken`.

## Emitted once, when the boards give way.
signal broken

## A cart must be at least this fast (pixels/sec) to smash through.
## Slower and it just bumps the boards.
@export var min_smash_speed: float = 60.0
## Screen shake strength in pixels when the boards break.
@export var break_shake: float = 3.0
@export var break_shake_time: float = 0.15

## While concealed the boards cannot be broken, however fast the cart. A
## room uses this for a wall that must be found (probed) before it can be
## smashed, so the two always happen in that order. Call reveal() to arm it.
@export var concealed: bool = false

var _broken: bool = false
var _tween: Tween

@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _sensor: Area2D = $ImpactSensor
@onready var _visual: Node2D = $Visual


func _ready() -> void:
	_sensor.body_entered.connect(_on_body_entered)


## Arms the boards: from now on a fast enough cart breaks them.
func reveal() -> void:
	concealed = false


func _physics_process(_delta: float) -> void:
	if _broken or concealed:
		return
	for body: Node2D in _sensor.get_overlapping_bodies():
		var cart: RailCart = body as RailCart
		if cart != null and cart.recent_speed() >= min_smash_speed:
			_break()
			return


func _break() -> void:
	_broken = true
	# Deferred: shapes can't be changed while physics is mid-step.
	_collision.set_deferred("disabled", true)
	_sensor.set_deferred("monitoring", false)
	ScreenShake.shake(break_shake, break_shake_time)
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_visual, "modulate:a", 0.0, 0.3)
	_tween.tween_property(_visual, "scale", Vector2(1.15, 1.6), 0.3)
	_tween.chain().tween_callback(queue_free)
	broken.emit()


# A slow bump rattles the boards so the player can see it was close.
func _on_body_entered(body: Node2D) -> void:
	var cart: RailCart = body as RailCart
	if _broken or concealed or cart == null or cart.recent_speed() >= min_smash_speed:
		return
	if _tween:
		_tween.kill()
	_visual.position = Vector2.ZERO
	_tween = create_tween()
	_tween.tween_property(_visual, "position:x", 2.0, 0.04)
	_tween.tween_property(_visual, "position:x", -2.0, 0.04)
	_tween.tween_property(_visual, "position:x", 0.0, 0.04)
