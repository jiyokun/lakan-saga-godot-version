#walk_state.gd
extends StateInterface

class_name WalkState

var character: CharacterBody2D

func enter(previous_state: String = "") -> void:
	if state_machine.sprite:
		state_machine.sprite.play("walk")
	character = state_machine.owner
	#print("Entering walk state")

func physics_update(delta):
	var direction = Input.get_axis("move_left", "move_right")
	
	character.move_and_slide()
	
	# Check if character is on ground
	if not character.is_on_floor():
		# Transition to FALL state (not jump!)
		state_machine.change_state("fall")
		return
	
	if direction == 0:
		state_machine.change_state("idle")
		return
	
	#character.velocity.x = direction * 200
	
	character.velocity.x = direction * state_machine.data.walk_speed
	#character.move_and_slide()
		
	
	# Flip sprite based on direction
	if state_machine.sprite:
		state_machine.sprite.flip_h = direction < 0

func handle_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("attack"):
		state_machine.change_state("attack")
	elif Input.is_action_just_pressed("jump") and character.can_jump():
		state_machine.change_state("jump")
