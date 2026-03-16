class_name MovementComponent extends Node

var wrestler: Wrestler

## The speed of the wrestler when walking.
@export var walk_speed: float = 80.0
## The speed of the wrestler when running.
@export var run_speed: float = 160.0
## The speed of the wrestler when carrying the opponent.
@export var carry_speed: float = 50.0

func _ready() -> void:
	wrestler = owner

## Moves the wrestler for a frame. Needs a direction and the speed_type.
func move(direction: Vector2, speed_type: String = "walk") -> void:
	var spd = walk_speed
	match speed_type:
		"run": spd = run_speed
		"carry": spd = carry_speed
	wrestler.velocity = direction.normalized() * spd
	wrestler.move_and_slide()

## Stops moving the wrestler. (sets their velocity to zero)
func stop() -> void:
	wrestler.velocity = Vector2.ZERO
	wrestler.move_and_slide()
