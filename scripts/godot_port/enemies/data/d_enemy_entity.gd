#d_enemy_entity.gd
extends Resource

class_name DEnemyEntity

# Godot's equivalent of a ScriptableObject: a plain Resource with @export
# fields, saved as a .tres file, editable in the Inspector, and reusable
# across multiple enemy instances -- e.g. res://enemies/data/e1_data.tres

@export var max_health: float = 50.0
@export var damage: float = 10.0
@export var damage_hop_speed: float = 3.0

@export var wall_check_distance: float = 20
@export var ledge_check_distance: float = 40

@export var min_agro_distance: float = 150
@export var max_agro_distance: float = 250

@export var close_range_action_distance: float = 60.0

@export_flags_2d_physics var what_is_ground: int = 1
@export_flags_2d_physics var what_is_player: int = 2
