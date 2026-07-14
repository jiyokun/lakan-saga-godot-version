#character_with_states.gd
extends CharacterBody2D

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var core: Core = $Core
@export var player_data: DPlayerData
var state_machine: StateMachine

# Shared across idle/walk/jump/fall so nobody's cap gets reset behind
# another state's back (e.g. passing through "fall" between jumps used to
# silently reset this and break the double-jump limit).
var jump_count: int = 0
var time_since_left_ground: float = 0.0

func can_jump() -> bool:
	if jump_count == 0:
		# The "grounded" jump -- allowed on the floor, or briefly after
		# leaving it (coyote time).
		return is_on_floor() or time_since_left_ground <= player_data.coyote_time
	return jump_count < player_data.max_jumps

func _ready() -> void:
	add_to_group("player")
	
	floor_snap_length = 8.0
	
	state_machine = StateMachine.new()
	state_machine.owner = self
	state_machine.sprite = sprite
	state_machine.data = player_data
	
	state_machine.add_state("idle", IdleState.new())
	state_machine.add_state("walk", WalkState.new())
	state_machine.add_state("jump", JumpState.new())
	state_machine.add_state("fall", FallState.new())
	state_machine.add_state("attack", AttackState.new())
	
	state_machine.set_initial_state("idle")

func _process(delta: float) -> void:
	state_machine.update(delta)
	
func _physics_process(delta: float) -> void:
	state_machine.physics_update(delta)
	
func _input(event: InputEvent) -> void:	
	state_machine.handle_input(event)
	
func get_current_state() -> String:
	return state_machine.get_current_state_name()

func take_damage(amount: float) -> void:
	# Forward to the Combat component	
	var combat: Combat = core.get_core_component("Combat")
	if combat:
		combat.take_damage(amount)
		#print("Player took ", amount, " damage!")
	else:
		push_warning("ERROR: Combat component not found or has no take_damage method")
	
		
