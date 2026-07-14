#enemy1.gd
extends EnemyEntity

class_name Enemy1

var idle_state: E1IdleState
var move_state: E1MoveState
var player_detected_state: E1PlayerDetectedState
var charge_state: E1ChargeState
var look_for_player_state: E1LookForPlayerState
var melee_attack_state: E1MeleeAttackState

@export var idle_state_data: DEnemyIdleState
@export var move_state_data: DEnemyMoveState
@export var player_detected_state_data: DEnemyPlayerDetectedState
@export var charge_state_data: DEnemyChargeState
@export var look_for_player_state_data: DEnemyLookForPlayerState
@export var melee_attack_state_data: DEnemyMeleeAttackState
@export var melee_attack_position: Marker2D
#@export var detection_area: Area2D

func _ready() -> void:
	super._ready()
		
	#detection_area.body_entered.connect(_on_body_entered)

	move_state = E1MoveState.new(state_machine, self, "move", move_state_data, self)
	idle_state = E1IdleState.new(state_machine, self, "idle", idle_state_data, self)
	player_detected_state = E1PlayerDetectedState.new(state_machine, self, "player_detected", player_detected_state_data, self)
	charge_state = E1ChargeState.new(state_machine, self, "charge", charge_state_data, self)
	look_for_player_state = E1LookForPlayerState.new(state_machine, self, "look_for_player", look_for_player_state_data, self)
	melee_attack_state = E1MeleeAttackState.new(state_machine, self, "melee_attack", melee_attack_position, melee_attack_state_data, self)

	state_machine.initialize(idle_state)
