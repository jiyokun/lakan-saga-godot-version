#e3_ranged_attack_state.gd
extends EnemyRangedAttackState

class_name E3RangedAttackState

var enemy: Enemy3


func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_attack_position: Marker2D, p_state_data: DEnemyRangedAttackState, p_enemy: Enemy3) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_attack_position, p_state_data)
	enemy = p_enemy

func enter() -> void:
	super.enter()
	#print("ENTERED e3 ranged_attack_state")

func logic_update() -> void:
	super.logic_update()
	if is_animation_finished:
		if is_player_in_min_agro_range:
			state_machine.change_state(enemy.player_detected_state)
		else:
			state_machine.change_state(enemy.look_for_player_state)
