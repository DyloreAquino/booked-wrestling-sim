class_name Hitbox extends Area2D

## Signal emitted that signifies that the hit connected with a hurtbox.
signal hit_connected(hurtbox: Hurtbox)

## The damage brought forth by this hit.
@export var damage: float = 5.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		hit_connected.emit(area)
		area.receive_hit(self)
