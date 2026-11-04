class_name StrikeDummy
extends CharacterBody2D
## A training post. It only reacts to being struck (flash and knockback),
## so the staff's feel can be tuned before any animal exists.

## How quickly knockback wears off (pixels/sec squared). Higher means a
## shorter slide.
@export var friction: float = 800.0
@export var flash_color: Color = Color.WHITE
@export var flash_time: float = 0.12

var _tween: Tween
# The flash is a shader on the sprite. The material is local to each
# dummy (set in the scene), so flashing one doesn't flash them all.
var _material: ShaderMaterial

@onready var _body: Sprite2D = $Body
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_material = _body.material as ShaderMaterial
	_material.set_shader_parameter("flash_color", flash_color)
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
	_tween = create_tween()
	_tween.tween_method(_set_flash, 1.0, 0.0, flash_time)


func _set_flash(amount: float) -> void:
	_material.set_shader_parameter("flash_amount", amount)
