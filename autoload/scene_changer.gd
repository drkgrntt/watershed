extends Node
## Moves the player between scenes with a fade. An autoload because it has
## to outlive the scene it is replacing (it is the one holding the fade).
## Each scene has its own Player; this places that player at a named
## SpawnPoint after the swap. Shared state (clock, trust) already lives in
## autoloads, so it carries over on its own, and NPCs place themselves by
## the clock when their scene loads.

## Emitted once the player is in place in the new scene, so the camera
## can jump to it instead of sliding from wherever it started.
signal arrived

@export var fade_time: float = 0.15

var _busy: bool = false
var _fade: ColorRect


func _ready() -> void:
	# Keep running while the tree is paused for the swap.
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	_fade = ColorRect.new()
	_fade.color = Color(0.094, 0.078, 0.145, 1.0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.modulate.a = 0.0
	layer.add_child(_fade)


func go_to(scene_path: String, spawn_id: StringName) -> void:
	if _busy:
		return
	if not ResourceLoader.exists(scene_path):
		push_warning("SceneChanger: no scene at '%s'" % scene_path)
		return
	_busy = true
	# Paused so nobody walks around, or wanders off, while the screen fades.
	get_tree().paused = true
	await _fade_to(1.0)
	get_tree().change_scene_to_file(scene_path)
	# The swap happens at the end of a frame; the second frame is when the
	# new scene's _ready functions have all run.
	await get_tree().process_frame
	await get_tree().process_frame
	_place_player(spawn_id)
	arrived.emit()
	await _fade_to(0.0)
	get_tree().paused = false
	_busy = false


## Fades out, runs `action`, and fades back in, with everything paused.
## For things that change the world without changing scene, like resting.
func blink(action: Callable) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = true
	await _fade_to(1.0)
	action.call()
	# A beat in the dark, so the change reads as time passing.
	await get_tree().create_timer(0.25, true).timeout
	await _fade_to(0.0)
	get_tree().paused = false
	_busy = false


func _place_player(spawn_id: StringName) -> void:
	var player: Node2D = get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return
	for node: Node in get_tree().get_nodes_in_group("spawn_point"):
		var spawn: SpawnPoint = node as SpawnPoint
		if spawn != null and spawn.id == spawn_id:
			player.global_position = spawn.global_position
			return
	push_warning("SceneChanger: no SpawnPoint '%s' in the new scene" % spawn_id)


func _fade_to(alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, fade_time)
	await tween.finished
