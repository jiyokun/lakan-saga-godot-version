#enemy_idle_state.gd
extends EnemyState

class_name EnemyIdleState

var state_data: DEnemyIdleState
var flip_after_idle: bool = false
var is_idle_time_over: bool = false
var idle_time: float = 0.0
var is_player_in_min_agro_range: bool = false

var movement: Movement

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyIdleState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")

func do_checks() -> void:
	super.do_checks()
	is_player_in_min_agro_range = entity.check_player_in_min_agro_range()

func enter() -> void:
	super.enter()
	movement.set_velocity_x(0.0)
	is_idle_time_over = false
	_set_random_idle_time()

func exit() -> void:
	super.exit()
	if flip_after_idle:
		movement.flip()
		flip_after_idle = false

func logic_update() -> void:
	super.logic_update()
	if (Time.get_ticks_msec() / 1000.0) >= start_time + idle_time:
		is_idle_time_over = true

func _set_random_idle_time() -> void:
	idle_time = randf_range(state_data.min_idle_time, state_data.max_idle_time)

func set_flip_after_idle(flip: bool) -> void:
	flip_after_idle = flip
