#enemy2.gd
extends EnemyEntity

class_name Enemy2

var idle_state: E2IdleState
var move_state: E2MoveState
var player_detected_state: E2PlayerDetectedState
var charge_state: E2ChargeState
var look_for_player_state: E2LookForPlayerState
var melee_attack_state: E2MeleeAttackState

@export var idle_state_data: DEnemyIdleState
@export var move_state_data: DEnemyMoveState
@export var player_detected_state_data: DEnemyPlayerDetectedState
@export var charge_state_data: DEnemyChargeState
@export var look_for_player_state_data: DEnemyLookForPlayerState
@export var melee_attack_state_data: DEnemyMeleeAttackState
@export var melee_attack_position: Marker2D


func _ready() -> void:
	super._ready()

	move_state = E2MoveState.new(state_machine, self, "move", move_state_data, self)
	idle_state = E2IdleState.new(state_machine, self, "idle", idle_state_data, self)
	player_detected_state = E2PlayerDetectedState.new(state_machine, self, "player_detected", player_detected_state_data, self)
	charge_state = E2ChargeState.new(state_machine, self, "charge", charge_state_data, self)
	look_for_player_state = E2LookForPlayerState.new(state_machine, self, "look_for_player", look_for_player_state_data, self)
	melee_attack_state = E2MeleeAttackState.new(state_machine, self, "melee_attack", melee_attack_position, melee_attack_state_data, self)

	state_machine.initialize(idle_state)
