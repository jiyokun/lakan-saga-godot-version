#enemy_charge_state.gd
extends EnemyState

class_name EnemyChargeState

var state_data: DEnemyChargeState
var is_player_in_min_agro_range: bool = false
var is_detecting_wall: bool = false
var is_detecting_ledge: bool = false
var is_charge_time_over: bool = false
var perform_close_range_action: bool = false

var movement: Movement
var collision_senses: CollisionSenses

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyChargeState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")
	collision_senses = core.get_core_component("CollisionSenses")

func do_checks() -> void:
	super.do_checks()
	is_player_in_min_agro_range = entity.check_player_in_min_agro_range()
	is_detecting_ledge = collision_senses.check_ledge()
	is_detecting_wall = collision_senses.check_wall()
	perform_close_range_action = entity.check_player_in_close_range_action()

func enter() -> void:
	super.enter()
	is_charge_time_over = false
	movement.set_velocity_x(state_data.charge_speed * movement.facing_direction)

func logic_update() -> void:
	super.logic_update()
	if (Time.get_ticks_msec() / 1000.0) >= start_time + state_data.charge_time:
		is_charge_time_over = true

	if is_detecting_wall or not is_detecting_ledge:
		movement.set_velocity_x(0.0)
