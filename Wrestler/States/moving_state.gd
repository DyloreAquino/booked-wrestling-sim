class_name Moving extends State
## Minimum time a wrestler is in moving state.
@export var min_time: float = 0.5
## Maximum time a wrestler is in moving state.
@export var max_time: float = 1.5

var wrestler: Wrestler
var timer: Timer
var direction: Vector2 = Vector2.RIGHT
var _reacted: bool = false

func _ready() -> void:
	wrestler = get_parent().get_parent()  # State -> StateMachine -> Wrestler
	timer = Timer.new()
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

## Upon enter, get direction from data and start timer.
func enter(previous_state: String, data: Dictionary = {}) -> void:
	_reacted = false
	direction = data.get("direction", Vector2.RIGHT)
	wrestler.set_facing(direction)
	wrestler.stamina.set_recovering(false)
	timer.start(randf_range(min_time, max_time))

## Upon exit, stop timer and movement.
func exit() -> void:
	timer.stop()
	wrestler.movement.stop()

## Every frame, check if opponent or ropes are near.
## If they are, deciding is still based on aggression.
func update(delta: float) -> void:
	if _reacted:
		return
	var context = wrestler.build_context()
	if context["opponent_near"] or context["near_ropes"]:
		_reacted = true
		if randf() < wrestler.stats.aggression:
			finished.emit("Neutral", {})

## Every frame, move and drain stamina.
func physics_update(delta: float) -> void:
	wrestler.movement.move(direction, "walk")
	wrestler.stamina.drain_over_time("moving", delta)

## When timer ends, go back to neutral.
func _on_timer_timeout() -> void:
	finished.emit("Neutral", {})
