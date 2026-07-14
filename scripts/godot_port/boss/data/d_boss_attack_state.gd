#d_boss_attack_state.gd
extends Resource

class_name DBossAttackState

@export var projectile_scene: PackedScene
@export var projectile_damage: float = 10.0
@export var projectile_speed: float = 300.0
@export var projectile_travel_distance: float = 1.0
@export var trigger_frame: int = 2
