#collision_senses.gd
extends CoreComponent

class_name CollisionSenses

# Assign these in the editor -- Marker2D nodes placed where the original
# Unity wallCheck/ledgeCheck Transforms were.
@export var wall_check: Marker2D
@export var ledge_check: Marker2D

@export var wall_check_distance: float = 20.0
@export var ledge_check_distance: float = 40.0

# Godot collision layers/masks are bitmasks (1-32), set these to match
# whichever physics layer your ground/enemies live on.
@export_flags_2d_physics var what_is_ground: int = 1
@export_flags_2d_physics var what_is_enemy: int = 0

var movement: Movement
var character: CharacterBody2D

func _ready() -> void:
	super._ready()
	movement = core.get_core_component("Movement")
	character = core.get_parent()

func _raycast(from: Vector2, direction: Vector2, distance: float, mask: int) -> bool:
	if not character:
		return false
		
	var space_state = character.get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(from, from + direction * distance, mask)
	query.exclude = [character.get_rid()]  # don't let the enemy hit its own collision shape
	var result = space_state.intersect_ray(query)
	return not result.is_empty()

func check_wall() -> bool:
	if not wall_check or not movement:
		return false
	#return _raycast(wall_check.global_position, movement.get_facing_vector(), wall_check_distance, what_is_ground)
	var hit = _raycast(wall_check.global_position, movement.get_facing_vector(), wall_check_distance, what_is_ground)
	#print("wall_check from ", wall_check.global_position, " dir ", movement.get_facing_vector(), " dist ", wall_check_distance, " -> ", hit)
	return hit

func check_ledge() -> bool:
	if not ledge_check:
		return false
	return _raycast(ledge_check.global_position, Vector2.DOWN, ledge_check_distance, what_is_ground)

func check_enemy() -> bool:
	if not ledge_check:
		return false
	return _raycast(ledge_check.global_position, Vector2.DOWN, ledge_check_distance, what_is_enemy)
