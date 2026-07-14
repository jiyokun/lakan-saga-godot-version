#e2_idle_state.gd
extends EnemyIdleState

class_name E2IdleState

var enemy: Enemy2


func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyIdleState, p_enemy: Enemy2) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	enemy = p_enemy


func logic_update() -> void:
	super.logic_update()
	if is_player_in_min_agro_range:
		state_machine.change_state(enemy.player_detected_state)
	elif is_idle_time_over:
		state_machine.change_state(enemy.move_state)
