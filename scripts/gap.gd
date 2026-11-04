class_name Gap
extends StaticBody2D
## A gap that blocks walking (physics layer 4, "gap"). It is built from
## several collision shapes, one of which is named BridgeSlot. Bridging
## turns that one off, leaving a walkable lane exactly where the bridge
## is, and only there.

@onready var _bridge_slot: CollisionShape2D = $BridgeSlot


func bridge() -> void:
	# Deferred: shapes can't be changed while physics is mid-step.
	_bridge_slot.set_deferred("disabled", true)
