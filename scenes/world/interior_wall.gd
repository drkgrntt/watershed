@tool
class_name InteriorWall
extends StaticBody2D
## A solid wall piece inside a room (a partition between two rooms of an
## inn, say). Set `size` in pixels; it builds its collision and brick
## picture from that, in the editor too. Its top-left is its position.

const WALL: Texture2D = preload("res://assets/art/stand_in/wall_brick.png")

@export var size: Vector2 = Vector2(16.0, 16.0):
	set(value):
		size = value
		if is_inside_tree():
			_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	for child: Node in get_children():
		child.queue_free()
	var shape: CollisionShape2D = CollisionShape2D.new()
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = size
	shape.shape = box
	shape.position = size * 0.5
	add_child(shape)
	var visual: TextureRect = TextureRect.new()
	visual.texture = WALL
	visual.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	visual.stretch_mode = TextureRect.STRETCH_TILE
	visual.size = size
	add_child(visual)
