#enemy3.gd
extends EnemyEntity

class_name Enemy3

var idle_state: E3IdleState
var move_state: E3MoveState
var player_detected_state: E3PlayerDetectedState
var look_for_player_state: E3LookForPlayerState
var melee_attack_state: E3MeleeAttackState
var ranged_attack_state: E3RangedAttackState

@export var idle_state_data: DEnemyIdleState
@export var move_state_data: DEnemyMoveState
@export var player_detected_state_data: DEnemyPlayerDetectedState
@export var look_for_player_state_data: DEnemyLookForPlayerState
@export var melee_attack_state_data: DEnemyMeleeAttackState
@export var ranged_attack_state_data: DEnemyRangedAttackState
@export var melee_attack_position: Marker2D
@export var ranged_attack_position: Marker2D


func _ready() -> void:
	super._ready()

	move_state = E3MoveState.new(state_machine, self, "move", move_state_data, self)
	idle_state = E3IdleState.new(state_machine, self, "idle", idle_state_data, self)
	player_detected_state = E3PlayerDetectedState.new(state_machine, self, "player_detected", player_detected_state_data, self)
	look_for_player_state = E3LookForPlayerState.new(state_machine, self, "look_for_player", look_for_player_state_data, self)
	melee_attack_state = E3MeleeAttackState.new(state_machine, self, "melee_attack", melee_attack_position, melee_attack_state_data, self)
	ranged_attack_state = E3RangedAttackState.new(state_machine, self, "ranged_attack", ranged_attack_position, ranged_attack_state_data, self)

	state_machine.initialize(idle_state)
