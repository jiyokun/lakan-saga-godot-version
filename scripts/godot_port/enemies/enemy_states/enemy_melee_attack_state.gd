#enemy_melee_attack_state.gd
extends EnemyAttackState

class_name EnemyMeleeAttackState

var state_data: DEnemyMeleeAttackState

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_attack_position: Marker2D, p_state_data: DEnemyMeleeAttackState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name, p_attack_position, p_state_data.trigger_frame)
	state_data = p_state_data

func trigger_attack() -> void:
	super.trigger_attack()

	var space_state = entity.get_world_2d().direct_space_state
	var shape = CircleShape2D.new()
	shape.radius = state_data.attack_radius

	var query = PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0, attack_position.global_position)
	query.collision_mask = state_data.what_is_player
		

	for result in space_state.intersect_shape(query):
		var body = result.collider
		if body.has_method("take_damage"):
			body.take_damage(state_data.attack_damage)
