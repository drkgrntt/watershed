@tool
class_name InteriorShell
extends Node2D
## A room of any size, built from its size in tiles: floor, walls with
## collision, a camera centred on it, and black around it. Like
## `room_shell`, but houses should feel house-sized, so the size is an
## export instead of fixed at one screen. It builds its own parts (a bit
## like a component that renders children from props), and as a @tool
## script it does so in the editor too, so you can place furniture on it.
## The room's top-left is this node's origin.

const TILE: int = 16
const FLOOR: Texture2D = preload("res://assets/art/stand_in/floor_sand.png")
const WALL: Texture2D = preload("res://assets/art/stand_in/wall_brick.png")
# The visible world is 640x336; the bottom 24px of the window is the HUD strip.
const PLAY_AREA: Vector2 = Vector2(640.0, 336.0)
const WINDOW_HEIGHT: float = 360.0

## Room size in tiles, walls included.
@export var size_tiles: Vector2i = Vector2i(16, 10):
	set(value):
		size_tiles = value
		if is_inside_tree():
			_rebuild()

var _built: Node2D


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if _built != null:
		_built.queue_free()
	_built = Node2D.new()
	_built.name = "Built"
	add_child(_built)
	var size: Vector2 = Vector2(size_tiles * TILE)
	_add_floor(size)
	_add_walls(size)
	if not Engine.is_editor_hint():
		_add_camera(size)
		_add_surround()


func _add_floor(size: Vector2) -> void:
	_built.add_child(_tiled(FLOOR, Rect2(Vector2.ZERO, size)))


func _add_walls(size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	_built.add_child(body)
	var t: float = float(TILE)
	for rect: Rect2 in [
		Rect2(0.0, 0.0, size.x, t),
		Rect2(0.0, size.y - t, size.x, t),
		Rect2(0.0, 0.0, t, size.y),
		Rect2(size.x - t, 0.0, t, size.y),
	]:
		var shape: CollisionShape2D = CollisionShape2D.new()
		var box: RectangleShape2D = RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.position + rect.size * 0.5
		body.add_child(shape)
		_built.add_child(_tiled(WALL, rect))


func _tiled(texture: Texture2D, rect: Rect2) -> TextureRect:
	var visual: TextureRect = TextureRect.new()
	visual.texture = texture
	visual.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	visual.stretch_mode = TextureRect.STRETCH_TILE
	visual.position = rect.position
	visual.size = rect.size
	return visual


# Centres the room in the play area (above the HUD strip). The camera sits
# in the middle of the 640x360 window, so the play area's centre is
# 12px above it.
func _add_camera(size: Vector2) -> void:
	var camera: Camera2D = Camera2D.new()
	camera.position = size * 0.5 + Vector2(0.0, WINDOW_HEIGHT * 0.5 - PLAY_AREA.y * 0.5)
	_built.add_child(camera)
	camera.make_current()


# Black around the room, and the same dark strip the town has at the bottom
# for the clock.
func _add_surround() -> void:
	var back: CanvasLayer = CanvasLayer.new()
	back.layer = -10
	var black: ColorRect = ColorRect.new()
	black.color = Color(0.094, 0.078, 0.145, 1.0)
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	back.add_child(black)
	_built.add_child(back)
