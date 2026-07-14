#b2_attack_state.gd
extends BossAttackState

class_name B2AttackState

var boss: Boss2


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossAttackState, p_attack_position: Marker2D, p_boss: Boss2) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data, p_attack_position)
	boss = p_boss


func enter() -> void:
	super.enter()
	movement.flip_towards_target(boss.target)


func logic_update() -> void:
	super.logic_update()
	if is_animation_finished:
		if is_detecting_ledge:
			state_machine.change_state(boss.idle_state)
		else:
			state_machine.change_state(boss.jump_state)


# Overridden rather than using the generic left/right BossAttackState
# behavior -- this boss aims a shot directly at wherever the player is at
# the moment of firing (see homing_projectile.gd's note on why this is a
# straight aimed shot rather than true continuous homing).
func trigger_attack() -> void:
	if not boss.target or not state_data.projectile_scene:
		return

	var projectile = state_data.projectile_scene.instantiate()
	projectile.global_position = attack_position.global_position
	entity.get_tree().current_scene.add_child(projectile)

	var direction_to_target = (boss.target.global_position - attack_position.global_position).normalized()

	if projectile.has_method("fire"):
		projectile.fire(direction_to_target * state_data.projectile_speed, state_data.projectile_damage)
	if "shooter" in projectile:
		projectile.shooter = entity
