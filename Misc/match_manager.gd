# MatchManager.gd
class_name MatchManager extends Node

@onready var match_context: MatchContext = $MatchContext

## Upon ready, initialize list of wrestlers in match context,
## and give each wrestler a way to get match_context.
func _ready() -> void:
	for w in get_tree().get_nodes_in_group("wrestlers"):
		match_context.wrestlers.append(w)
		w.match_context = match_context
