class_name StateMachine extends Node

## The initial state of the state machine when ready.
@export var initial_state: State = null

## Initial state will be first child of this node when initial_state is empty.
@onready var state: State = (func get_initial_state() -> State:
	return initial_state if initial_state != null else get_child(0)
).call()

## On ready, connect all finished signals to the transition func.
## Enter the current state.
func _ready() -> void:
	for state_node: State in find_children("*", "State"):
		state_node.finished.connect(_transition_to_next_state)

	await owner.ready
	state.enter("")

## Do handle_input of state.
func _unhandled_input(event: InputEvent) -> void:
	state.handle_input(event)

## Do process of state.
func _process(delta: float) -> void:
	state.update(delta)

## Physics process of state.
func _physics_process(delta: float) -> void:
	state.physics_update(delta)

## Check if state exists, update state variable, exit and enter.
func _transition_to_next_state(target_state_path: String, data: Dictionary = {}) -> void:
	if not has_node(target_state_path):
		printerr(owner.name + ": Trying to transition to state " + target_state_path + " but it does not exist.")
		return

	var previous_state_path := state.name
	state.exit()
	state = get_node(target_state_path)
	state.enter(previous_state_path, data)
