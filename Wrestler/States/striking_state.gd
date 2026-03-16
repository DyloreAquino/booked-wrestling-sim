class_name Striking extends State

var wrestler: Wrestler
var current_strike: StrikeData = null

func _ready() -> void:
	wrestler = get_parent().get_parent()  # State -> StateMachine -> Wrestler

## Upon enter, pick a strike and play its animation.
func enter(previous_state: String, data: Dictionary = {}) -> void:
	current_strike = data.get("strike", wrestler.brain.pick_strike())
	if current_strike == null:
		finished.emit("Neutral", {})
		return
	wrestler.stamina.drain(current_strike.stamina_cost)
	wrestler.hitbox.damage = current_strike.damage
	wrestler.animation.play_anim(current_strike.animation_name)
	# listen for animation finish
	wrestler.animation.anim_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)

## Upon exit, deactivate hitbox and disconnect signal if still connected.
func exit() -> void:
	wrestler.hitbox.set_deferred("monitoring", false)
	if wrestler.animation.anim_finished.is_connected(_on_animation_finished):
		wrestler.animation.anim_finished.disconnect(_on_animation_finished)

## Called by AnimationPlayer via AnimationComponent at the active frame of the strike.
## Enable this via a call track in the animation itself.
func activate_hitbox() -> void:
	wrestler.hitbox.damage = current_strike.damage
	wrestler.hitbox.monitoring = true

## Called by AnimationPlayer via AnimationComponent to deactivate hitbox.
func deactivate_hitbox() -> void:
	wrestler.hitbox.monitoring = false

## When animation ends, ask brain what to do next.
func _on_animation_finished(anim_name: String) -> void:
	var next = wrestler.brain.decide_next("Striking", wrestler.build_context())
	finished.emit(next, _build_data(next))

## Builds data to pass into the next state.
func _build_data(next_state: String) -> Dictionary:
	match next_state:
		"Striking":
			return { "strike": wrestler.brain.pick_strike() }
	return {}
