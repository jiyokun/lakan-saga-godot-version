#d_enemy_melee_attack_state.gd
extends Resource

class_name DEnemyMeleeAttackState

@export var attack_radius: float = 50
@export var attack_damage: float = 10.0
@export_flags_2d_physics var what_is_player: int = 2

# Which frame (0-indexed) of the attack animation actually deals damage --
# same fire_frame concept we used for the player's projectile.
@export var trigger_frame: int = 2
