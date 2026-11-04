class_name StrikeDummy
extends CharacterBody2D
## A training post. It only reacts to being struck (flash and knockback),
## so the staff's feel can be tuned before any animal exists.

## How quickly knockback wears off (pixels/sec squared). Higher means a
## shorter slide.
@export var friction: float = 800.0
@export var flash_color: Color = Color.WHITE
@export var flash_time: float = 0.12

var _base_color: Color
var _tween: Tween

@onready var _body: ColorRect = $Body
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_base_color = _body.color
	_hurtbox.struck.connect(_on_struck)


func _physics_process(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	move_and_slide()


func _on_struck(direction: Vector2, force: float) -> void:
	velocity = direction * force
	_flash()


func _flash() -> void:
	if _tween:
		_tween.kill()
	_body.color = flash_color
	_tween = create_tween()
	_tween.tween_property(_body, "color", _base_color, flash_time)
