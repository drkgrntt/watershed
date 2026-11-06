class_name Door
extends Node2D
## A way into another scene. It only reports through its Interactable and
## asks SceneChanger to do the move. The destination is a path, not a
## PackedScene: a house and its door back would otherwise load each other
## in a circle, which Godot refuses.

@export_file("*.tscn") var destination: String = ""
## `id` of the SpawnPoint in the destination scene to arrive at.
@export var arrival_id: StringName = &""

@onready var _interactable: Interactable = $Interactable


func _ready() -> void:
	_interactable.interacted.connect(_on_interacted)


func _on_interacted() -> void:
	SceneChanger.go_to(destination, arrival_id)
