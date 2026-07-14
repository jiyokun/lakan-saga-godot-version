#b2_move_state.gd
extends BossMoveState

class_name B2MoveState

var boss: Boss2


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossMoveState, p_boss: Boss2) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func enter() -> void:
	super.enter()
	movement.gravity_scale = 1.0
	movement.set_velocity_x(state_data.movement_speed * boss.enraged_speed_multiplier * -movement.facing_direction)


func exit() -> void:
	super.exit()
	if is_detecting_wall:
		movement.flip_towards_target(boss.target)


func logic_update() -> void:
	super.logic_update()

	if is_detecting_wall:
		movement.set_velocity_x(0.0)
		movement.flip_towards_target(boss.target)

	if is_move_time_over:
		if boss.is_enraged:
			if randi_range(0, 2) == 2:
				state_machine.change_state(boss.jump_state)
			else:
				state_machine.change_state(boss.attack_state)
		else:
			movement.flip_towards_target(boss.target)
			state_machine.change_state(boss.attack_state)
