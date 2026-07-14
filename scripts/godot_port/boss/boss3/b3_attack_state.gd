#b3_attack_state.gd
extends BossAttackState

class_name B3AttackState

var boss: Boss3


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossAttackState, p_attack_position: Marker2D, p_boss: Boss3) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_state_data, p_attack_position)
	boss = p_boss


func logic_update() -> void:
	super.logic_update()
	if is_animation_finished:
		if randi_range(0, 1) == 0:
			state_machine.change_state(boss.move_state)
		else:
			state_machine.change_state(boss.jump_state)


# Same aimed-shot behavior as Boss2's attack (see homing_projectile.gd).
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
