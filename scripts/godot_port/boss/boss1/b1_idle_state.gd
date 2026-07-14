#b1_idle_state.gd
extends BossIdleState

class_name B1IdleState

var boss: Boss1


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossIdleState, p_boss: Boss1) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func logic_update() -> void:
	super.logic_update()
	if is_idle_time_over:
		state_machine.change_state(boss.move_state)
