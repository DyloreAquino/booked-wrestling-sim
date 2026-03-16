class_name HealthComponent extends Node

## Signals a change in the health. Returns the new health. 
signal health_changed(new_health: float)
## Signals that the wrestler has been knocked down.
signal knockdown_triggered()
## Signals that the wrestler has been stunned.
signal stunned_triggered()

var wrestler: Wrestler

## Maximum health of wrestler. Usually 100.
@export var max_health: float = 100.0
## Wrestler's determination stat. dummy for now, should be in wrestler personality stats.
@export var determination: float = 0.05
## hits above this cause knockdown
@export var knockdown_impact_threshold: float = 15.0  
var current_health: float = max_health


func _ready() -> void:
	wrestler = owner
	current_health = max_health

## Subtracts from health.
func take_damage(amount: float) -> void:
	current_health = clamp(current_health - amount, 0.0, max_health)
	health_changed.emit(current_health)
	
	var impact = amount / current_health
	
	if impact >= knockdown_impact_threshold:
		knockdown_triggered.emit()
	else:
		stunned_triggered.emit()

## Since kickout probability is based on health.
func get_kickout_probability() -> float:
	# At full health: ~1.0. At 0 health: determination (min ~0.01)
	var base = get_health_ratio()
	return clamp(base + determination, 0.01, 1.0)

## Gets the ratio of the current health to the maximum.
func get_health_ratio() -> float:
	return current_health / max_health

## Resets health to max.
func reset() -> void:
	current_health = max_health
