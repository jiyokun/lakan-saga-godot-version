#e1_charge_state.gd
extends EnemyChargeState

class_name E1ChargeState

var enemy: Enemy1

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyChargeState, p_enemy: Enemy1) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	enemy = p_enemy

func do_checks() -> void:
	super.do_checks()
	if perform_close_range_action:
		state_machine.change_state(enemy.melee_attack_state)

func logic_update() -> void:
	super.logic_update()

	if not is_detecting_ledge or is_detecting_wall:
		state_machine.change_state(enemy.look_for_player_state)
	elif is_charge_time_over:
		#if perform_close_range_action:
			#print("CHARGE_STATE: switching to melee_attack_state")
			#state_machine.change_state(enemy.melee_attack_state)
		#elif is_player_in_min_agro_range:
			#state_machine.change_state(enemy.player_detected_state)		
		if is_player_in_min_agro_range:
			state_machine.change_state(enemy.player_detected_state)	
