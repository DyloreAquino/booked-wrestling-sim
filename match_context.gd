class_name MatchContext extends Node

var wrestlers: Array[Wrestler] = []

## Get a list of wrestlers other than the requester wrestler.
func get_others(requester: Wrestler) -> Array[Wrestler]:
	return wrestlers.filter(func(w): return w != requester)

## Get the nearest wrestler from the requester wrestler.
func get_nearest(requester: Wrestler) -> Wrestler:
	var others = get_others(requester)
	var nearest: Wrestler = null
	var min_dist = INF
	for w in others:
		var d = requester.global_position.distance_to(w.global_position)
		if d < min_dist:
			min_dist = d
			nearest = w
	return nearest
