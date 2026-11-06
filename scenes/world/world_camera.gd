class_name WorldCamera
extends Camera2D
## The world camera, kept small and swappable. The camera style is still
## undecided, so both are here behind one `mode` export: screen-by-screen
## (classic Zelda) and continuous follow. Flip it in the Inspector, even
## while the game is running, to compare them.

enum Mode { SCREEN, FOLLOW }

@export var mode: Mode = Mode.SCREEN
## Size of one screen of world in pixels. 640x336 is the 40x21 tiles of
## a room; the bottom 24px of the 640x360 window is the HUD strip.
@export var screen_size: Vector2 = Vector2(640.0, 336.0)
## Seconds the camera takes to slide to the next screen.
@export var slide_time: float = 0.25
## How tightly FOLLOW mode trails the player. Higher is stiffer.
@export var follow_stiffness: float = 10.0

var _target: Node2D
var _screen: Vector2i = Vector2i.ZERO
var _tween: Tween


func _ready() -> void:
	_target = get_tree().get_first_node_in_group("player") as Node2D
	if _target == null:
		push_warning("WorldCamera: no node in the 'player' group")
		return
	SceneChanger.arrived.connect(_snap_to_target)
	_snap_to_target()


# Jumps straight to the player's screen. Used at load and after a door,
# where sliding from the old spot would be wrong.
func _snap_to_target() -> void:
	if _target == null:
		return
	if _tween != null:
		_tween.kill()
	_screen = _screen_of(_target.global_position)
	global_position = _center_of(_screen) if mode == Mode.SCREEN else _target.global_position


func _process(delta: float) -> void:
	# Shake lives in the camera's offset, so the world moves and the HUD
	# does not.
	offset = ScreenShake.offset
	if _target == null:
		return
	match mode:
		Mode.SCREEN:
			_update_screen()
		Mode.FOLLOW:
			_update_follow(delta)


func _update_screen() -> void:
	var current: Vector2i = _screen_of(_target.global_position)
	if current == _screen:
		return
	_screen = current
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "global_position", _center_of(_screen), slide_time) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _update_follow(delta: float) -> void:
	if _tween != null and _tween.is_running():
		_tween.kill()
	var weight: float = 1.0 - exp(-follow_stiffness * delta)
	# Whole pixels only, so the picture stays crisp.
	global_position = global_position.lerp(_target.global_position, weight).round()


func _screen_of(point: Vector2) -> Vector2i:
	return Vector2i(floori(point.x / screen_size.x), floori(point.y / screen_size.y))


# The camera sits at the middle of the 640x360 window, but a screen is only
# 336 tall and starts at the top of it, so the centre is 180 below its top.
func _center_of(screen: Vector2i) -> Vector2:
	return Vector2(
		screen.x * screen_size.x + screen_size.x * 0.5,
		screen.y * screen_size.y + 180.0,
	)
