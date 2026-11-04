extends CanvasLayer
## The one dialogue box, registered as an autoload so any NPC, sign or
## door can call DialogueBox.show_lines(...) without wiring.
## The game is paused while it is open: conversation time costs nothing
## on the day clock, and nobody wanders off mid-sentence.

signal dialogue_finished

var _lines: Array[String] = []
var _index: int = 0

@onready var _label: Label = $Panel/Label


func _ready() -> void:
	hide()


func show_lines(lines: Array[String]) -> void:
	if lines.is_empty():
		return
	_lines = lines
	_index = 0
	_label.text = _lines[0]
	show()
	get_tree().paused = true


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_action_pressed("interact"):
		return
	get_viewport().set_input_as_handled()
	_index += 1
	if _index >= _lines.size():
		_finish()
	else:
		_label.text = _lines[_index]


func _finish() -> void:
	hide()
	get_tree().paused = false
	dialogue_finished.emit()
