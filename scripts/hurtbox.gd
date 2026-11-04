class_name Hurtbox
extends Area2D
## Marks the part of something that the staff can strike. Like
## Interactable, it only reports: the owner listens for `struck` and
## decides what a hit means (knockback, a flash, a scared animal).
## Lives on the "hurtbox" physics layer.

## `direction` is the way the blow travelled, `force` how hard it landed.
signal struck(direction: Vector2, force: float)


func receive_strike(direction: Vector2, force: float) -> void:
	struck.emit(direction, force)
