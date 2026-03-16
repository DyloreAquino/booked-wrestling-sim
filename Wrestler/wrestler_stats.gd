class_name WrestlerStats extends Resource

@export var health: float = 100.0
@export var stamina: float = 100.0
@export var aggression: float = 0.5
@export var theatrics: float = 0.5
@export var striker: float = 0.5
@export var technicality: float = 0.5
@export var aerial: float = 0.5
@export var determination: float = 0.5
@export var strikes: Array[StrikeData] = []

var finisher_available: bool = false
var is_carrying: bool = false
var is_on_floor: bool = false
var probability_to_end_match: float = 0.0
