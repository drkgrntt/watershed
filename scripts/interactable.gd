class_name Interactable
extends Area2D
## Marks something the player can interact with (talk to, open, read).
## It knows nothing about what happens next: its owner listens for
## `interacted` and decides. Lives on the "interactable" physics layer
## so the player's sensor can find it.

## Emitted when the player presses interact while this is the nearest one.
signal interacted

## Where the "you can interact" arrow floats, relative to this node.
## The default sits above a 16px character's head; doors override it.
@export var prompt_offset: Vector2 = Vector2(0.0, -14.0)


func interact() -> void:
	interacted.emit()
