#boss_finite_state_machine.gd
extends RefCounted

class_name BossFiniteStateMachine

var current_state: BossState


func initialize(starting_state: BossState) -> void:
	current_state = starting_state
	current_state.enter()


func change_state(new_state: BossState) -> void:
	if current_state:
		current_state.exit()
	current_state = new_state
	current_state.enter()
