#b2_enraged_state.gd
extends BossEnragedState

class_name B2EnragedState

var boss: Boss2


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossEnragedState, p_boss: Boss2) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func enter() -> void:
	super.enter()
	boss.change_boss_color(Color.RED)


func logic_update() -> void:
	super.logic_update()

	if is_detecting_wall:
		movement.set_velocity_x(0.0)
		movement.flip_towards_target(boss.target)

	if is_enraged_move_time_over or not is_detecting_ledge:
		movement.flip_towards_target(boss.target)
		state_machine.change_state(boss.jump_state)

	if is_detecting_ledge:
		state_machine.change_state(boss.move_state)
