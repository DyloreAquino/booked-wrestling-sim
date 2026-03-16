class_name Hurtbox extends Area2D

var wrestler: Wrestler

func _ready() -> void:
	wrestler = owner  # Hurtbox is direct child of Wrestler

## Receive the hit. Calls the health component to take damage.
func receive_hit(hitbox: Hitbox) -> void:
	wrestler.health.take_damage(hitbox.damage)
