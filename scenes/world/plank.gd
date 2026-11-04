class_name Plank
extends Node2D
## A loose plank lying beyond a small gap. Hooking its eye bolt drags it
## across the gap so it spans it, and then you can walk over. It only
## slides one way and stays put once bridged.

## Emitted once the plank is in place. The room connects this to the
## gap it spans (Gap.bridge), so the plank never has to know about it.
signal bridged

## How far the plank slides to span the gap. Must point from where it
## starts toward the player's side.
@export var slide_offset: Vector2 = Vector2(-48.0, 0.0)

var _bridged: bool = false

@onready var _hook_point: HookPoint = $HookPoint


func _ready() -> void:
	_hook_point.hooked.connect(_on_hooked)


func _on_hooked(toward: Vector2) -> void:
	# Pulling from the wrong side would drag it away from the gap. Ignore.
	if _bridged or toward.dot(slide_offset) <= 0.0:
		return
	_bridged = true
	_hook_point.enabled = false
	var tween: Tween = create_tween()
	tween.tween_property(self, "position", position + slide_offset, _hook_point.drag_time) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_callback(_on_slide_finished)


func _on_slide_finished() -> void:
	bridged.emit()
