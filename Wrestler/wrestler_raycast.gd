class_name WrestlerRaycast extends RayCast2D

var wrestler : Wrestler

func _ready():
	wrestler = owner

func is_hitting_wrestler() -> bool:
	return get_collider() is Hurtbox and get_collider() != wrestler.hurtbox

func is_hitting_rope() -> bool:
	## TODO: Change this to the actual object name for the ropes.
	#return get_collider() is Node
	return false
