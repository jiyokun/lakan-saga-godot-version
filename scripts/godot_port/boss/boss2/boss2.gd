#boss2.gd
extends BossEntity

class_name Boss2

var idle_state: B2IdleState
var move_state: B2MoveState
var jump_state: B2JumpState
var attack_state: B2AttackState
var enraged_state: B2EnragedState

@export var idle_state_data: DBossIdleState
@export var move_state_data: DBossMoveState
@export var jump_state_data: DBossJumpState
@export var attack_state_data: DBossAttackState
@export var enraged_state_data: DBossEnragedState
@export var attack_position: Marker2D

var enraged_speed_multiplier: float = 1.0

signal enraged_status_changed

var _stats: Stats


func _ready() -> void:
	super._ready()

	_stats = core.get_core_component("Stats")

	move_state = B2MoveState.new(state_machine, self, "move", move_state_data, self)
	idle_state = B2IdleState.new(state_machine, self, "idle", idle_state_data, self)
	jump_state = B2JumpState.new(state_machine, self, "jump", jump_state_data, self)
	attack_state = B2AttackState.new(state_machine, self, "attack", attack_state_data, attack_position, self)
	enraged_state = B2EnragedState.new(state_machine, self, "enraged", enraged_state_data, self)

	state_machine.initialize(idle_state)

	is_enraged = false
	enraged_speed_multiplier = 1.0


func _process(_delta: float) -> void:
	if _stats.current_health <= enraged_state_data.enraged_health_threshold and _stats.current_health > 0 and not is_enraged:
		is_enraged = true
		enraged_speed_multiplier = enraged_state_data.enraged_speed_multiplier
		enraged_color = Color.RED
		change_boss_color(enraged_color)
		enraged_status_changed.emit()
		state_machine.change_state(enraged_state)
	elif _stats.current_health <= 0:
		is_enraged = false
		state_machine.change_state(idle_state)
		reset_color()

	if state_machine.current_state:
		state_machine.current_state.logic_update()
