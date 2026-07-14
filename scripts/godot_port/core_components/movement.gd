#movement.gd
extends CoreComponent

class_name Movement

@export var sprite_drawn_facing_left: bool = false
@export var facing_dependent_nodes: Array[Node2D] = []
var _base_positions: Dictionary = {}

var character: CharacterBody2D
var facing_direction: int = 1
var gravity_scale: float = 1.0

func _ready() -> void:
	super._ready()
	# The entity root (CharacterBody2D) is Core's parent, and Core is this
	# node's parent -- same "grandparent" relationship Unity's
	# GetComponentInParent<Rigidbody2D>() relied on.
	character = core.get_parent()
	#facing_direction = 1 if character.scale.x >= 0 else -1
	
	var currently_visually_right = (character.scale.x >= 0) != sprite_drawn_facing_left
	facing_direction = 1 if currently_visually_right else -1
	for n in facing_dependent_nodes:
		_base_positions[n] = n.position.x * facing_direction

func set_velocity_x(velocity: float) -> void:
	character.velocity.x = velocity

func set_velocity_y(velocity: float) -> void:
	character.velocity.y = velocity

func set_velocity_zero() -> void:
	character.velocity = Vector2.ZERO

func check_if_should_flip(x_input: int) -> void:
	if x_input != 0 and x_input != facing_direction:
		flip()

# Flips the entire entity by mirroring its scale, same effect as Unity's
# transform.Rotate(0, 180, 0) -- every child (sprite, wall/ledge/player
# checks) flips along with it automatically since they inherit the parent
# transform.
func flip() -> void:
	facing_direction *= -1
	#character.scale.x *= -1
	var sprite := character.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
	if sprite:
		sprite.flip_h = not sprite.flip_h
	for n in facing_dependent_nodes:
		n.position.x = _base_positions[n] * facing_direction	


func flip_towards_target(target: Node2D) -> void:
	if target == null:
		return
	var direction_to_target = target.global_position.x - character.global_position.x
	#if (direction_to_target > 0 and facing_direction == 1) or (direction_to_target < 0 and facing_direction == -1):
	if (direction_to_target > 0 and facing_direction == -1) or (direction_to_target < 0 and facing_direction == 1):	
		flip()

# The direction "right" currently points in world space, accounting for the
# scale flip above -- equivalent to Unity's transform.right.
func get_facing_vector() -> Vector2:
	#return character.global_transform.x.normalized()
	return Vector2.RIGHT * facing_direction
