#boss_jump_state.gd
extends BossState

class_name BossJumpState

var state_data: DBossJumpState
var is_detecting_wall: bool = false
var is_detecting_ledge: bool = false

var movement: Movement
var collision_senses: CollisionSenses
var stats: Stats


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossJumpState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")
	collision_senses = core.get_core_component("CollisionSenses")
	stats = core.get_core_component("Stats")


func do_checks() -> void:
	super.do_checks()
	is_detecting_ledge = collision_senses.check_ledge()
	is_detecting_wall = collision_senses.check_wall()
