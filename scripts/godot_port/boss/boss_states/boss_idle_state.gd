#boss_idle_state.gd
extends BossState

class_name BossIdleState

var state_data: DBossIdleState
var is_idle_time_over: bool = false
var idle_time: float = 0.0


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossIdleState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data


func enter() -> void:
	super.enter()
	is_idle_time_over = false
	idle_time = randf_range(state_data.min_idle_time, state_data.max_idle_time)


func logic_update() -> void:
	super.logic_update()
	if (Time.get_ticks_msec() / 1000.0) >= start_time + idle_time:
		is_idle_time_over = true
