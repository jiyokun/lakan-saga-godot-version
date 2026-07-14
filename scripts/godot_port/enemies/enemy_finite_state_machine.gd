#enemy_finite_state_machine.gd
extends RefCounted

class_name EnemyFiniteStateMachine

var current_state: EnemyState


func initialize(starting_state: EnemyState) -> void:
	current_state = starting_state
	current_state.enter()


func change_state(new_state: EnemyState) -> void:
	if current_state:
		current_state.exit()
	current_state = new_state
	current_state.enter()
