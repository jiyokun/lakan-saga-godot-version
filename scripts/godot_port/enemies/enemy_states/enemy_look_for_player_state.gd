#enemy_look_for_player_state.gd
extends EnemyState

class_name EnemyLookForPlayerState

var state_data: DEnemyLookForPlayerState
var turn_immediately: bool = false
var is_player_in_min_agro_range: bool = false
var is_all_turns_done: bool = false
var is_all_turns_time_done: bool = false

var last_turn_time: float = 0.0
var amount_of_turns_done: int = 0

var movement: Movement

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyLookForPlayerState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")

func enter() -> void:
	super.enter()
	amount_of_turns_done = 0
	is_all_turns_done = false
	is_all_turns_time_done = false
	last_turn_time = start_time


func do_checks() -> void:
	super.do_checks()
	is_player_in_min_agro_range = entity.check_player_in_min_agro_range()

func logic_update() -> void:
	super.logic_update()
	var now = Time.get_ticks_msec() / 1000.0

	if turn_immediately or (now >= last_turn_time + state_data.time_between_turns and not is_all_turns_done):
		movement.flip()
		last_turn_time = now
		amount_of_turns_done += 1
		turn_immediately = false

	if amount_of_turns_done >= state_data.amount_of_turns:
		is_all_turns_done = true
		is_all_turns_time_done = true

func set_turn_immediately(flip: bool) -> void:
	turn_immediately = flip
