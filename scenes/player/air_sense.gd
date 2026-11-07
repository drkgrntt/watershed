class_name AirSense
extends Node
## Tells the lantern what the air around the player is like. It reads the
## AirZones by group each physics frame and hands the worst one to the
## lantern, so neither the zones nor the lantern know about the other.
## Built in code by the player, like Probe and Brace.

var lantern: Lantern

var _level: AirZone.Level = AirZone.Level.CLEAN
var _draught: Vector2 = Vector2.ZERO


func _physics_process(_delta: float) -> void:
	if lantern == null:
		return
	var here: Vector2 = (get_parent() as Node2D).global_position
	var level: AirZone.Level = AirZone.Level.CLEAN
	var draught: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group(AirZone.GROUP):
		var zone: AirZone = node as AirZone
		if zone == null or not zone.contains(here) or zone.level < level:
			continue
		# The worst air wins, and its draught is the one that leans the flame.
		if zone.level > level or draught == Vector2.ZERO:
			draught = zone.draught
		level = zone.level
	if level == _level and draught == _draught:
		return
	_level = level
	_draught = draught
	lantern.set_air(level, draught)
