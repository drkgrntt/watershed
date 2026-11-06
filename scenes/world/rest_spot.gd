class_name RestSpot
extends Node2D
## Somewhere to rest: a bed, later benches and campfires. Interacting
## fades out, skips to the next period of the day, and fades back in.
## Resting is always free; nothing is spent and nothing is blocked.

@onready var _interactable: Interactable = $Interactable


func _ready() -> void:
	_interactable.interacted.connect(_on_interacted)


func _on_interacted() -> void:
	SceneChanger.blink(GameClock.rest)
