#d_enemy_ranged_attack_state.gd
extends Resource

class_name DEnemyRangedAttackState

@export var projectile_scene: PackedScene
@export var projectile_damage: float = 10.0
@export var projectile_speed: float = 300.0
@export var projectile_travel_distance: float = 10.0

@export var trigger_frame: int = 2
@export var attack_cooldown: float = 1.5  # seconds to wait before firing again
