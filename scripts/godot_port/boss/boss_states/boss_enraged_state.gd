#boss_enraged_state.gd
extends BossState

class_name BossEnragedState

var state_data: DBossEnragedState
var is_detecting_wall: bool = false
var is_detecting_ledge: bool = false
var is_enraged_move_time_over: bool = false

var movement: Movement
var collision_senses: CollisionSenses


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossEnragedState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")
	collision_senses = core.get_core_component("CollisionSenses")


func do_checks() -> void:
	super.do_checks()
	is_detecting_ledge = collision_senses.check_ledge()
	is_detecting_wall = collision_senses.check_wall()


func enter() -> void:
	super.enter()
	is_enraged_move_time_over = false
	movement.set_velocity_x(state_data.enraged_speed * -movement.facing_direction)


func exit() -> void:
	super.exit()
	movement.set_velocity_x(0.0)


func logic_update() -> void:
	super.logic_update()
	if (Time.get_ticks_msec() / 1000.0) >= start_time + state_data.enraged_move_time:
		is_enraged_move_time_over = true
