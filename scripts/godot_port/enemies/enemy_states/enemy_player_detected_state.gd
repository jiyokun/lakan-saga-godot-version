#enemy_player_detected_state.gd
extends EnemyState

class_name EnemyPlayerDetectedState

var state_data: DEnemyPlayerDetectedState
var is_player_in_min_agro_range: bool = false
var is_player_in_max_agro_range: bool = false
var perform_long_range_action: bool = false
var perform_close_range_action: bool = false

var movement: Movement

func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_state_data: DEnemyPlayerDetectedState) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	movement = core.get_core_component("Movement")

func do_checks() -> void:
	super.do_checks()
	is_player_in_min_agro_range = entity.check_player_in_min_agro_range()
	is_player_in_max_agro_range = entity.check_player_in_max_agro_range()
	perform_close_range_action = entity.check_player_in_close_range_action()
	
	# "Far" simply means: the player is detected (within max agro range) but
	# not close enough to melee. No separate marker/distance value needed --
	# this reuses the same close_range_action_distance vs max_agro_distance
	# band already defined on the entity data.
	perform_long_range_action = is_player_in_max_agro_range and not perform_close_range_action

func enter() -> void:
	super.enter()
	perform_long_range_action = false
	movement.set_velocity_x(0.0)

func logic_update() -> void:
	super.logic_update()
	#if (Time.get_ticks_msec() / 1000.0) >= start_time + state_data.long_range_action_time:
		#perform_long_range_action = true
