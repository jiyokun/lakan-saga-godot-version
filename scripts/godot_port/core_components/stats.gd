#stats.gd
extends CoreComponent

class_name Stats

signal health_zero

@export var max_health: float = 50.0

var current_health: float
var _already_dead: bool = false

func _ready() -> void:
	super._ready()
	current_health = max_health

func decrease_health(amount: float) -> float:
	current_health = clamp(current_health - amount, 0.0, max_health)

	if current_health <= 0.0 and not _already_dead:
		_already_dead = true
		health_zero.emit()

	return current_health

func increase_health(amount: float) -> void:
	current_health = clamp(current_health + amount, 0.0, max_health)
