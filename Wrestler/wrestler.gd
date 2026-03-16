class_name Wrestler extends CharacterBody2D

@onready var state_machine: StateMachine = $StateMachine
@onready var brain: WrestlerBrain = $WrestlerBrain
@onready var movement: MovementComponent = $MovementComponent
@onready var health: HealthComponent = $HealthComponent
@onready var stamina: StaminaComponent = $StaminaComponent
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var hitbox: Hitbox = $Hitbox
@onready var animation: AnimationComponent = $AnimationComponent
@onready var front_raycast: WrestlerRaycast = $FrontRaycast
@onready var back_raycast: WrestlerRaycast = $BackRaycast

@export var stats: WrestlerStats
@export var match_context: MatchContext

## Runtime state flags
var facing: Vector2 = Vector2.RIGHT
var finisher_available: bool = false
var is_carrying: bool = false
var is_on_floor: bool = false

func set_facing(direction: Vector2) -> void:
	facing = direction.normalized()
	var sign_x = sign(facing.x) if facing.x != 0.0 else 1.0
	front_raycast.position.x = abs(front_raycast.position.x) * sign_x
	front_raycast.target_position.x = abs(front_raycast.target_position.x) * sign_x
	back_raycast.position.x = abs(back_raycast.position.x) * -sign_x
	back_raycast.target_position.x = abs(back_raycast.target_position.x) * -sign_x
	hitbox.position.x = abs(hitbox.position.x) * sign_x

func build_context() -> Dictionary:
	var opponent = match_context.get_nearest(self)
	return {
		"opponent_near": front_raycast.is_hitting_wrestler() or back_raycast.is_hitting_wrestler(),
		"opponent_downed": opponent and opponent.state_machine.state.name == "Knockdown",
		"opponent_state": opponent.state_machine.state.name if opponent else "",
		"stamina_ratio": stamina.get_stamina_ratio(),
		"health_ratio": health.get_health_ratio(),
		"finisher_available": finisher_available,
		## TODO: Replace this with actual Rope object once Rope is ok
		"near_ropes": front_raycast.is_hitting_rope() or back_raycast.is_hitting_rope(),
		"is_carrying": is_carrying,
		"is_on_floor": is_on_floor,
	}
