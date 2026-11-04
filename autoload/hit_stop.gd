extends Node
## A brief freeze of the whole game on impact. It is an autoload because
## it changes Engine.time_scale: if the node that asked for the freeze
## were deleted mid-wait, time would stay stopped forever. An autoload
## is never deleted, so it always restores time.

var _frozen: bool = false


func freeze(duration: float) -> void:
	if _frozen or duration <= 0.0:
		return
	_frozen = true
	Engine.time_scale = 0.0
	# Arguments: time, process_always, process_in_physics, ignore_time_scale.
	# The last one matters: without it this timer would freeze too.
	await get_tree().create_timer(duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_frozen = false
