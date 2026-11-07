class_name HookPoint
extends Node2D
## Something on a thing that the staff's hook tip can catch, like an eye
## bolt on a plank or a ring on a lever. It has no collision: the hook
## finds points through this group, by simple geometry.
## Like Hurtbox, it only reports. The owner listens for `hooked` and
## decides what being pulled means.

## Emitted when the hook catches. `toward` is the unit direction from this
## point to the player, i.e. the way the thing is being pulled.
signal hooked(toward: Vector2)

const GROUP: StringName = &"hook_points"

## Whether the hook can currently catch this. Owners turn it off once the
## point has done its job.
@export var enabled: bool = true
## Seconds the hook holds on while the thing moves. Shared by the staff's
## animation and the owner's own movement so the two stay in step.
@export var drag_time: float = 0.25
## Nearest distance the hook will catch this from. Negative uses the
## hook's own minimum (it leaves close range to the strike); a point that
## has no strike alternative can set it small so it can be pulled up close.
@export var min_range: float = -1.0


func _ready() -> void:
	add_to_group(GROUP)


func hook(toward: Vector2) -> void:
	hooked.emit(toward)
