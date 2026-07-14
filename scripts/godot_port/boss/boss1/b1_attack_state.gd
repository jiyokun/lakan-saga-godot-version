#b1_attack_state.gd
extends BossAttackState

class_name B1AttackState

var boss: Boss1


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossAttackState, p_attack_position: Marker2D, p_boss: Boss1) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data, p_attack_position)
	boss = p_boss


func logic_update() -> void:
	super.logic_update()
	if is_animation_finished:
		if is_detecting_ledge:
			state_machine.change_state(boss.idle_state)
		else:
			state_machine.change_state(boss.jump_state)
