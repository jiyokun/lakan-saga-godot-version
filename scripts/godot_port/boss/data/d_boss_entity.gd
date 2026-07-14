#d_boss_entity.gd
extends Resource

class_name DBossEntity

@export var max_health: float = 50.0
@export var attack_radius: float = 50
@export var damage: float = 10.0
@export var level_num: int = 1

@export var wall_check_distance: float = 20
@export var ledge_check_distance: float = 40

@export var min_agro_distance: float = 300
@export var max_agro_distance: float = 400
@export var close_range_action_distance: float = 100

@export_flags_2d_physics var what_is_ground: int = 1
@export_flags_2d_physics var what_is_player: int = 2
