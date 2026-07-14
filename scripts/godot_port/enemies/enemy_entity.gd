#enemy_entity.gd
extends CharacterBody2D

class_name EnemyEntity

@export var entity_data: DEnemyEntity

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var core: Core = $Core

# Area2D child covering the enemy's body -- same contact-damage pattern
# already built for BossEntity. Corresponds to Unity's ObstacleCollisionHandler
# (referenced in Death.cs's HandleEnemyDeath, disabled on death) -- Combat
# implementing IDamageable just means enemies/player/boss can ALL receive
# damage; this is the separate piece that actually deals damage on touch.
@onready var contact_damage_area: Area2D = get_node_or_null("ContactDamageArea")

# Marker2D placed where you want the "look toward player" raycast to
# originate from -- equivalent of Unity's playerCheck Transform.
@export var player_check: Marker2D

var state_machine: EnemyFiniteStateMachine

var _movement: Movement

var _last_close_range_result: bool = false

func _ready() -> void:
	add_to_group("enemy")
	state_machine = EnemyFiniteStateMachine.new()
	_movement = core.get_core_component("Movement")

	if contact_damage_area and not contact_damage_area.body_entered.is_connected(_on_contact_area_body_entered):
		contact_damage_area.body_entered.connect(_on_contact_area_body_entered)

	# Subclasses (Enemy1, Enemy2, ...) build their specific states and call
	# state_machine.initialize(...) in their own _ready() AFTER calling
	# super._ready() -- same order Unity's Awake() chain used.

func _on_contact_area_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage") and entity_data:
		body.take_damage(entity_data.damage)

func _process(delta: float) -> void:
	if state_machine.current_state:
		state_machine.current_state.logic_update()
	else:
		push_warning("WARNING: No current state in enemy!")	
	core.logic_update()
	

const GRAVITY := 980.0  # matches the player's gravity value for consistency


func _physics_process(delta: float) -> void:
	velocity.y += GRAVITY * delta
	if state_machine.current_state:
		state_machine.current_state.physics_update()
	move_and_slide()


func _check_player_in_range(distance: float) -> bool:
	if not player_check or not entity_data:
		return false
	var space_state = get_world_2d().direct_space_state
	var direction = _movement.get_facing_vector() if _movement else Vector2.RIGHT
	var query = PhysicsRayQueryParameters2D.create(
		player_check.global_position,
		player_check.global_position + direction * distance,
		entity_data.what_is_player
	)
	var result = space_state.intersect_ray(query)
	return not result.is_empty()


func check_player_in_min_agro_range() -> bool:
	return _check_player_in_range(entity_data.min_agro_distance)


func check_player_in_max_agro_range() -> bool:
	return _check_player_in_range(entity_data.max_agro_distance)


func check_player_in_close_range_action() -> bool:
	#return _check_player_in_range(entity_data.close_range_action_distance)
	var result = _check_player_in_range(entity_data.close_range_action_distance)
	#print("close_range_action check: ", result, " (distance=", entity_data.close_range_action_distance, ", what_is_player=", entity_data.what_is_player, ")")
	if result != _last_close_range_result:
		#print("close_range_action check CHANGED to: ", result)
		_last_close_range_result = result
	return result

# This is what the player's projectile/attacks call via has_method("take_damage").
# Forwards to the Combat CoreComponent, which decreases Stats.current_health
# and handles the invulnerability blink -- same pattern as the player.
func take_damage(amount: float) -> void:
	var combat: Combat = core.get_core_component("Combat")
	if combat:
		combat.take_damage(amount)
		
