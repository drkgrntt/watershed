class_name Sign
extends Node2D
## A sign you can read: stand next to it and press interact. It reports
## through its Interactable and shows its text in the one dialogue box.
## Some signs are already painted into the town as tiles. For those, turn
## `draw_sprite` off and place this node on top: it then adds only the
## reading, and the tile keeps providing the picture and the collision.

## What the sign says. Short: a young reader may be playing.
@export_multiline var text: String = ""
## Draw our own sign and block movement. Off when a sign tile is already
## painted underneath.
@export var draw_sprite: bool = true

@onready var _interactable: Interactable = $Interactable


func _ready() -> void:
	if not draw_sprite:
		$Sprite.hide()
		$Body/CollisionShape2D.set_deferred("disabled", true)
	_interactable.interacted.connect(_on_interacted)


func _on_interacted() -> void:
	if text.is_empty():
		return
	DialogueBox.show_lines([text])
