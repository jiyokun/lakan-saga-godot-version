#d_player_data.gd
extends Resource
 
class_name DPlayerData
 
# Same idea as DEnemyEntity/DBossEntity -- a plain Resource with @export
# fields, saved as a .tres, editable in the Inspector. Assign one of these
# to the Player's `player_data` export and every state reads from it
# instead of hardcoded numbers.
 
@export_group("Movement")
@export var walk_speed: float = 200.0
@export var gravity: float = 980.0
 
@export_group("Jump")
@export var jump_velocity: float = -400.0
@export var max_jumps: int = 2
@export var coyote_time: float = 0.15

@export_group("Fall")
@export var fall_gravity_multiplier: float = 1.5  # Fall 1.5x faster than normal
@export var fall_gravity = 1200.0
@export var air_control_multiplier: float = 0.8

@export_group("Landing Effect")
@export var land_squash_scale: Vector2 = Vector2(1.08, 0.92)
@export var land_squash_duration: float = 0.12 

@export_group("Attack")
@export var attack_fire_frame: int = 3
@export var attack_max_time: float = 1.5
