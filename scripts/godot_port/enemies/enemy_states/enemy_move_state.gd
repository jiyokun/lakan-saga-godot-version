#enemy_move_state.gd
extends EnemyState

class_name EnemyMoveState

var state_data: DEnemyMoveState
var is_detecting_wall: bool = false
var is_detecting_ledge: bool = false
var is_player_in_min_agro_range: bool = false

var movement: Movement
var collision_senses: CollisionSenses

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyMoveState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")
	collision_senses = core.get_core_component("CollisionSenses")

func do_checks() -> void:
	super.do_checks()
	is_detecting_ledge = collision_senses.check_ledge()
	is_detecting_wall = collision_senses.check_wall()
	is_player_in_min_agro_range = entity.check_player_in_min_agro_range()

func enter() -> void:
	super.enter()
	movement.set_velocity_x(state_data.movement_speed * movement.facing_direction)

func physics_update() -> void:
	super.physics_update()
	#print("MOVE STATE physics_update called! Velocity: ", entity.velocity)  # DEBUG
	# Do checks in physics for more accurate collision detection
	do_checks()
	
	# Apply movement speed every frame	
	movement.set_velocity_x(state_data.movement_speed * movement.facing_direction)
