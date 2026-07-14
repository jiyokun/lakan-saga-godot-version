#b2_jump_state.gd
extends BossJumpState

class_name B2JumpState

var boss: Boss2
var time_in_air_before_move: float = 0.0
var has_moved: bool = false


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossJumpState, p_boss: Boss2) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data)
	boss = p_boss


func enter() -> void:
	super.enter()

	# Equivalent of the original's FaderAnim "FadeInAnim" bool -- a
	# screen-fade tied to a LevelChanger-tagged object. Not ported yet
	# (LevelChanger.cs wasn't part of the enemy/boss AI port), so this is a
	# no-op hook: it looks for a node in the "level_changer" group with a
	# set_fade_in(bool) method, and just skips it if none exists.
	_set_fade_in(true)

	movement.gravity_scale = 0.0  # floaty rise while jumping, no falling
	movement.set_velocity_y(-state_data.jump_force)
	movement.flip_towards_target(boss.target)
	time_in_air_before_move = state_data.time_in_air_before_move
	has_moved = false


func exit() -> void:
	super.exit()
	_set_fade_in(false)
	if is_detecting_wall:
		movement.set_velocity_x(0.0)
		movement.flip_towards_target(boss.target)


func logic_update() -> void:
	super.logic_update()

	if not is_detecting_ledge and not has_moved:
		if (Time.get_ticks_msec() / 1000.0) >= start_time + time_in_air_before_move:
			state_machine.change_state(boss.move_state)
			has_moved = true


func _set_fade_in(active: bool) -> void:
	var level_changers = entity.get_tree().get_nodes_in_group("level_changer")
	for lc in level_changers:
		if lc.has_method("set_fade_in"):
			lc.set_fade_in(active)
