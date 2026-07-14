#enemy_ranged_attack_state.gd
extends EnemyAttackState

class_name EnemyRangedAttackState

var state_data: DEnemyRangedAttackState
var cooldown_end_time: float = 0.0

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_attack_position: Marker2D, p_state_data: DEnemyRangedAttackState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_attack_position, p_state_data.trigger_frame)
	state_data = p_state_data

 
func is_cooldown_over() -> bool:
	return (Time.get_ticks_msec() / 1000.0) >= cooldown_end_time

func exit() -> void:
	super.exit()
	cooldown_end_time = (Time.get_ticks_msec() / 1000.0) + state_data.attack_cooldown

func trigger_attack() -> void:
	super.trigger_attack()

	if not state_data.projectile_scene:
		push_warning("EnemyRangedAttackState: no projectile_scene assigned")
		return

	var projectile = state_data.projectile_scene.instantiate()
	projectile.global_position = attack_position.global_position

	if "shooter" in projectile:
		projectile.shooter = entity

	# Assumes the same Projectile API we built for the player
	# (direction: int, speed: float, damage: int, shooter: Node).
	# Adjust these field names if your projectile scene differs.
	#if "direction" in projectile:
		#projectile.direction = movement.facing_direction
	#if "speed" in projectile:
		#projectile.speed = state_data.projectile_speed
	#if "damage" in projectile:
		#projectile.damage = state_data.projectile_damage
	#if "shooter" in projectile:
		#projectile.shooter = entity
		
	# Preferred API: a fire(velocity, damage) method (e.g. HomingProjectile).
	if projectile.has_method("fire"):
		var dir := Vector2(movement.facing_direction, 0)
		projectile.fire(dir * state_data.projectile_speed, state_data.projectile_damage)
	else:
		# Fallback: the older direction/speed/damage property API.
		if "direction" in projectile:
			projectile.direction = movement.facing_direction
		if "speed" in projectile:
			projectile.speed = state_data.projectile_speed
		if "damage" in projectile:
			projectile.damage = state_data.projectile_damage	

	entity.get_tree().current_scene.add_child(projectile)
	#print("RANGED ATTACK FIRED: projectile=", projectile, " at ", projectile.global_position, " facing_direction=", movement.facing_direction)
