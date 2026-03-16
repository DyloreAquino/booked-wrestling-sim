class_name WrestlerBrain extends Node

var wrestler: Wrestler

func _ready() -> void:
	wrestler = owner

## Assistant function to direct which decision branch to continue on.
## Needs the current_state its on and a context which has relevant information for the decision.
func decide_next(current_state: String, context: Dictionary) -> String:
	match current_state:
		"Neutral": return decide_from_neutral(context)
		"Moving": return decide_from_moving(context)
		"Striking": return decide_from_striking(context)
		_: return "Neutral"

## Decides what state to go next from neutral.
func decide_from_neutral(context: Dictionary) -> String:
	var scores = {}
	var stamina_penalty = (1.0 - context.get("stamina_ratio", 1.0)) * 0.3

	scores["Moving"] = wrestler.stats.aggression
	scores["Taunting"] = wrestler.stats.theatrics

	if context.get("opponent_near"):
		scores["Striking"] = wrestler.stats.striker - stamina_penalty
		scores["Grappling"] = wrestler.stats.technicality - stamina_penalty
		scores["Taunting"] -= 0.6
		scores["Moving"] = 1.0 - wrestler.stats.aggression

	if context.get("opponent_downed"):
		scores["Taunting"] = scores.get("Taunting", wrestler.stats.theatrics) + 0.3
		scores["Pinning"] = (wrestler.stats.aggression + wrestler.stats.determination) / 2.0

	if context.get("near_ropes"):
		scores["ForcedMovement"] = (wrestler.stats.aerial + wrestler.stats.aggression) / 2.0
		scores["Apron"] = wrestler.stats.aerial

	return weighted_random(scores)

## Decides what state to go next from moving. Always neutral.
func decide_from_moving(context: Dictionary) -> String:
	return "Neutral"

## Decides what to do after a strike.
func decide_from_striking(context: Dictionary) -> String:
	var scores = {}
	var stamina_penalty = (1.0 - context.get("stamina_ratio", 1.0)) * 0.3

	# chain another strike or reset
	scores["Striking"] = wrestler.stats.striker - stamina_penalty
	scores["Neutral"] = 1.0 - wrestler.stats.aggression

	# if opponent is downed, consider pinning
	if context.get("opponent_downed"):
		scores["Pinning"] = (wrestler.stats.aggression + wrestler.stats.determination) / 2.0

	return weighted_random(scores)

## Picks a strike from the wrestler's moveset.
## For now just picks randomly — brain scoring per strike can come later.
func pick_strike() -> StrikeData:
	var strikes = wrestler.stats.strikes
	if strikes.is_empty():
		return null
	return strikes[randi() % strikes.size()]

## Picks a key from a scores dictionary using weighted random selection.
## Higher scores are more likely to win but not guaranteed.
func weighted_random(scores: Dictionary) -> String:
	# filter out zero or negative scores — they should never win
	var valid = {}
	for key in scores:
		if scores[key] > 0.0:
			valid[key] = scores[key]

	if valid.is_empty():
		return "Neutral"

	# sum all valid scores
	var total = 0.0
	for key in valid:
		total += valid[key]

	# roll a random point along the total
	var roll = randf() * total

	# walk through until we pass the roll
	var cumulative = 0.0
	for key in valid:
		cumulative += valid[key]
		if roll <= cumulative:
			return key

	# fallback
	return valid.keys().back()
