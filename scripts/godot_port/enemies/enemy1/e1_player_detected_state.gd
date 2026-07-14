#e1_player_detected_state.gd
extends EnemyPlayerDetectedState

class_name E1PlayerDetectedState

var enemy: Enemy1

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyPlayerDetectedState, p_enemy: Enemy1) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	enemy = p_enemy

func do_checks() -> void:
	super.do_checks()
	if perform_close_range_action:
		state_machine.change_state(enemy.melee_attack_state)

func logic_update() -> void:
	super.logic_update()
		
	#if perform_close_range_action:
		#print("PLAYER_DETECTED: switching to melee_attack_state")
		#state_machine.change_state(enemy.melee_attack_state)
	#elif perform_long_range_action:
		#state_machine.change_state(enemy.charge_state)
	#elif not is_player_in_max_agro_range:
		#state_machine.change_state(enemy.look_for_player_state)
	
	if perform_long_range_action:
		state_machine.change_state(enemy.charge_state)
	elif not is_player_in_max_agro_range:
		state_machine.change_state(enemy.look_for_player_state)	
