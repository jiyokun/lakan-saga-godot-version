#e3_look_for_player_state.gd
extends EnemyLookForPlayerState

class_name E3LookForPlayerState

var enemy: Enemy3


func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyLookForPlayerState, p_enemy: Enemy3) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	enemy = p_enemy


func logic_update() -> void:
	super.logic_update()
	if is_player_in_min_agro_range:
		state_machine.change_state(enemy.player_detected_state)
	elif is_all_turns_time_done:
		state_machine.change_state(enemy.move_state)
