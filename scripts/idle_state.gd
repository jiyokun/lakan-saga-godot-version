#idle_state.gd
extends StateInterface

class_name IdleState
var character: CharacterBody2D
var grounded = false

func enter(previous_state: String = "") -> void:	
	#print("Entering idle state")
	character = state_machine.owner
	
	if state_machine.sprite:		
		state_machine.sprite.play("idle")
		
func physics_update(delta):	
	character.velocity.y += state_machine.data.gravity * delta
	
	# CRITICAL: Move and slide every physics frame!
	character.move_and_slide()
	
	if character.is_on_floor():
		grounded = true
		character.velocity.y = 0
		character.velocity.x = 0
		character.jump_count = 0
		character.time_since_left_ground = 0.0
		if state_machine.sprite:
			state_machine.sprite.play("idle")
	else:
		grounded = false
		# If not on ground, we're falling - transition to fall
		
		state_machine.change_state("fall")

func handle_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("attack"):
		state_machine.change_state("attack")
	elif (Input.is_action_just_pressed("move_left")	or Input.is_action_just_pressed("move_right")) and character.is_on_floor():
		state_machine.change_state("walk")		
	elif Input.is_action_pressed("jump") and character.can_jump():
		state_machine.change_state("jump")
