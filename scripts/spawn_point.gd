class_name SpawnPoint
extends Marker2D
## A named spot where the player can arrive: just outside a door, say.
## Doors name the spawn point they lead to, like a route name in a router.

@export var id: StringName = &""


func _ready() -> void:
	add_to_group("spawn_point")
