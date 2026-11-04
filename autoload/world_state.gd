extends Node
## Story state that outlives any one room. For now that is only trust.
## Flags and the season clock join this later; the reservoir level moves
## on story beats, never with GameClock.

## Emitted whenever one character's trust changes.
signal trust_changed(character_id: StringName, new_value: int)

# Trust is per character and never a single karma number.
var _trust: Dictionary[StringName, int] = {}


func get_trust(character_id: StringName) -> int:
	return _trust.get(character_id, 0)


func set_trust(character_id: StringName, value: int) -> void:
	_trust[character_id] = value
	trust_changed.emit(character_id, value)


func add_trust(character_id: StringName, amount: int) -> void:
	set_trust(character_id, get_trust(character_id) + amount)
