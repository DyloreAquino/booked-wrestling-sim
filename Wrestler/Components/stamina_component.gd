class_name StaminaComponent extends Node

## Emits when stamina is changed.
signal stamina_changed(new_stamina: float)
## Emits when stamina is zero.
signal stamina_depleted()

var wrestler: Wrestler

## Maximum stamina of wrestler. Usually 100.
@export var max_stamina: float = 100.0
## The recovery rate of stamina per second.
@export var recovery_rate: float = 8.0
## The stamina drain rate when wrestler is moving.
@export var drain_rate_moving: float = 4.0
## The stamina drain rate when wrestler is striking.
@export var drain_rate_striking: float = 8.0
## The stamina drain rate when wrestler is carrying someone.
@export var drain_rate_carrying: float = 6.0
## The stamina drain rate when wrestler is grappling someone.
@export var drain_rate_grappling: float = 6.0

var current_stamina: float = max_stamina
var is_recovering: bool = false

func _ready() -> void:
	wrestler = owner
	current_stamina = max_stamina

## For each frame, if is_recovering is true, replenish stamina.
func _process(delta: float) -> void:
	if is_recovering:
		replenish(recovery_rate * delta)

## Drains the stamina of a certain amount.
func drain(amount: float) -> void:
	current_stamina = clamp(current_stamina - amount, 0.0, max_stamina)
	stamina_changed.emit(current_stamina)
	if current_stamina <= 0.0:
		stamina_depleted.emit()

## Drains the stamina over time based on rate.
func drain_over_time(rate_key: String, delta: float) -> void:
	var rate = 0.0
	match rate_key:
		"moving":    rate = drain_rate_moving
		"striking":  rate = drain_rate_striking
		"carrying":  rate = drain_rate_carrying
		"grappling": rate= drain_rate_grappling
	drain(rate * delta)

## Replenishes stamina of a certain amount.
func replenish(amount: float) -> void:
	current_stamina = clamp(current_stamina + amount, 0.0, max_stamina)
	stamina_changed.emit(current_stamina)

## Set the wrestler's recovering state.
func set_recovering(value: bool) -> void:
	is_recovering = value

## Gets the ratio between the current stamina over the maximum.
func get_stamina_ratio() -> float:
	return current_stamina / max_stamina
