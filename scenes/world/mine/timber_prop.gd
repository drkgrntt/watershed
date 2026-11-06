class_name TimberProp
extends StaticBody2D
## A rotten timber prop holding up a beam. It is solid until the staff
## knocks it out; what that does to the mine (a pile falling across a path,
## a way opening) is up to the room, which listens for `knocked_out`.
## The strike is the whole verb: this is the staff teaching that it breaks
## brittle things, before the player has to weigh a consequence.

## Emitted once, when the prop gives way.
signal knocked_out

## Strikes needed. 1 for a plainly rotten prop; more for a sturdier one
## that wobbles first, so the player learns it is the right target.
@export var hits_to_break: int = 1
@export var break_shake: float = 2.5
@export var break_shake_time: float = 0.2

var _hits: int = 0
var _broken: bool = false
var _tween: Tween

@onready var _collision: CollisionShape2D = $CollisionShape2D
@onready var _hurtbox: Hurtbox = $Hurtbox
@onready var _visual: Node2D = $Visual


func _ready() -> void:
	_hurtbox.struck.connect(_on_struck)


func _on_struck(_direction: Vector2, _force: float) -> void:
	if _broken:
		return
	_hits += 1
	if _hits >= hits_to_break:
		_break()
	else:
		_wobble()


func _wobble() -> void:
	if _tween:
		_tween.kill()
	_visual.position = Vector2.ZERO
	_tween = create_tween()
	_tween.tween_property(_visual, "position:x", 1.5, 0.04)
	_tween.tween_property(_visual, "position:x", -1.5, 0.04)
	_tween.tween_property(_visual, "position:x", 0.0, 0.04)


func _break() -> void:
	_broken = true
	# Deferred: shapes and areas can't change while physics is mid-step.
	_collision.set_deferred("disabled", true)
	_hurtbox.set_deferred("monitorable", false)
	ScreenShake.shake(break_shake, break_shake_time)
	if _tween:
		_tween.kill()
	_tween = create_tween().set_parallel(true)
	_tween.tween_property(_visual, "rotation", deg_to_rad(80.0), 0.25)
	_tween.tween_property(_visual, "modulate:a", 0.0, 0.35)
	_tween.chain().tween_callback(queue_free)
	knocked_out.emit()
