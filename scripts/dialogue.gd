class_name Dialogue
extends Resource
## A character's lines, as data. The tier with the highest `min_trust`
## that the player has reached wins, so tiers can be listed in any order.

@export var tiers: Array[DialogueTier] = []


func get_lines(trust: int) -> Array[String]:
	var best: DialogueTier = null
	for tier: DialogueTier in tiers:
		if tier.min_trust > trust:
			continue
		if best == null or tier.min_trust > best.min_trust:
			best = tier
	var no_lines: Array[String] = []
	return best.lines if best else no_lines
