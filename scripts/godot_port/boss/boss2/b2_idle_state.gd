#b2_idle_state.gd
extends BossIdleState

class_name B2IdleState

var boss: Boss2


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossIdleState, p_boss: Boss2) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func logic_update() -> void:
	super.logic_update()
	if is_idle_time_over:
		state_machine.change_state(boss.jump_state)
