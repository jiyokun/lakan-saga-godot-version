#d_boss_enraged_state.gd
extends Resource

class_name DBossEnragedState

@export var enraged_speed: float = 6.0
@export var enraged_speed_multiplier: float = 2.0
@export var enraged_move_time: float = 2.0
@export var enraged_health_threshold: float = 200.0
@export var enraged_health_threshold_percent: float = 0.5  # 0.5 = enrage at 50% health
