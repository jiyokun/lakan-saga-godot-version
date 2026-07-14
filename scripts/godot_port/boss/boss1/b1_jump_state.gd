#b1_jump_state.gd
extends BossJumpState

class_name B1JumpState

var boss: Boss1
var time_in_air_before_attack: float = 0.0
var has_attacked: bool = false
var _last_ledge_state = null
 

func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossJumpState, p_boss: Boss1) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func enter() -> void:
	super.enter()
	movement.set_velocity_y(-state_data.jump_force)  # Godot's Y axis is inverted vs Unity's
	movement.flip_towards_target(boss.target)
	time_in_air_before_attack = state_data.time_in_air_before_attack
	has_attacked = false
	_last_ledge_state = null
	#print("JUMP ENTER: velocity_y=", -state_data.jump_force, " time_in_air_before_attack=", time_in_air_before_attack)


func logic_update() -> void:
	super.logic_update()
	
	if is_detecting_ledge != _last_ledge_state:
		#print("is_detecting_ledge CHANGED to: ", is_detecting_ledge, " at t=", (Time.get_ticks_msec() / 1000.0) - start_time, "s into jump, ledge_check global pos=", collision_senses.ledge_check.global_position)
		_last_ledge_state = is_detecting_ledge

	if not is_detecting_ledge and not has_attacked:
		if (Time.get_ticks_msec() / 1000.0) >= start_time + time_in_air_before_attack:
			#print("-> TRANSITION TO ATTACK (timed path)")
			state_machine.change_state(boss.attack_state)
			has_attacked = true
	elif is_detecting_ledge and not has_attacked:
		#if boss.is_enraged:
			#if randi_range(0, 1) == 0:
				#print("-> TRANSITION TO MOVE (enraged, ledge detected, coin flip: move)")
				#state_machine.change_state(boss.move_state)
			#else:
				#print("-> TRANSITION TO ATTACK (enraged, ledge detected, coin flip: attack)")
				#state_machine.change_state(boss.attack_state)
				#has_attacked = true
		#else:
			#print("-> TRANSITION TO MOVE (not enraged, ledge detected)")
			#state_machine.change_state(boss.move_state)
			
		if randi_range(0, 1) == 0:
			#print("-> TRANSITION TO MOVE (enraged, ledge detected, coin flip: move)")
			state_machine.change_state(boss.move_state)
		else:
			#print("-> TRANSITION TO ATTACK (enraged, ledge detected, coin flip: attack)")
			state_machine.change_state(boss.attack_state)
			has_attacked = true	
	else:
		#print("-> TRANSITION TO IDLE (already attacked)")
		state_machine.change_state(boss.idle_state)
