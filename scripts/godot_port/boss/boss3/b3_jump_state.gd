#b3_jump_state.gd
extends BossJumpState

class_name B3JumpState

var boss: Boss3
var time_in_air_before_move: float = 0.0
var has_moved: bool = false


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossJumpState, p_boss: Boss3) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func enter() -> void:
	super.enter()
	movement.set_velocity_y(-state_data.jump_force)
	movement.flip_towards_target(boss.target)
	time_in_air_before_move = state_data.time_in_air_before_move
	has_moved = false


func logic_update() -> void:
	super.logic_update()

	# Boss3 randomizes which landing condition it waits for each frame --
	# matches the original's per-frame coin flip exactly, quirky as that is.
	if randi_range(0, 1) == 0:
		if not is_detecting_ledge and not has_moved:
			if (Time.get_ticks_msec() / 1000.0) >= start_time + time_in_air_before_move:
				state_machine.change_state(boss.move_state)
				has_moved = true
	else:
		if is_detecting_ledge:
			state_machine.change_state(boss.move_state)
