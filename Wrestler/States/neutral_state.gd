class_name Neutral extends State
## Minimum time a wrestler is in neutral state.
@export var min_time: float = 0.1
## Maximum time a wrestler is in neutral state.
@export var max_time: float = 0.4

var wrestler: Wrestler
var timer: Timer

func _ready() -> void:
	wrestler = get_parent().get_parent()  # State -> StateMachine -> Wrestler
	timer = Timer.new()
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	add_child(timer)

## Upon enter, start a timer to wait.
func enter(previous_state: String, data: Dictionary = {}) -> void:
	wrestler.stamina.set_recovering(true)
	var wait_time = randf_range(min_time, max_time)
	timer.start(wait_time)

## Upon exit, stop the timer.
func exit() -> void:
	timer.stop()
	wrestler.stamina.set_recovering(false)

## Every frame, check if the opponent is near.
func update(delta: float) -> void:
	var context = wrestler.build_context()
	if context["opponent_near"]:
		_decide()

## When timer stops, decide.
func _on_timer_timeout() -> void:
	_decide()

## Calls the wrestler's brain to decide on the next state.
## Transitions to that next state.
func _decide() -> void:
	var next = wrestler.brain.decide_next("Neutral", wrestler.build_context())
	print(next)
	finished.emit(next, _build_data(next))

## Builds data to pass into the next state on transition.
func _build_data(next_state: String) -> Dictionary:
	match next_state:
		"Moving":
			var opponent = wrestler.match_context.get_nearest(wrestler)
			var toward = (opponent.global_position - wrestler.global_position).normalized() if opponent else Vector2.RIGHT
			if randf() < wrestler.stats.aggression:
				return { "direction": toward }
			else:
				return { "direction": Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized() }
		"Striking":
			return { "strike": wrestler.brain.pick_strike() }
	return {}
