#jump_state.gd
extends StateInterface

class_name JumpState

var character: CharacterBody2D

func enter(previous_state: String = "") -> void:
	character = state_machine.owner
	character.jump_count += 1
			
	if state_machine.sprite:
		state_machine.sprite.play("jump")
	
	#character.velocity.y = -400
	character.velocity.y = state_machine.data.jump_velocity
	#print("Entering jump state")

func physics_update(delta):
	
	#character.velocity.y += 980 * delta
	character.velocity.y += state_machine.data.gravity * delta
	
	var direction = Input.get_axis("move_left", "move_right")
	#character.velocity.x = direction * 200
	character.velocity.x = direction * state_machine.data.walk_speed
	character.move_and_slide()
	
	if direction != 0 and state_machine.sprite:
		state_machine.sprite.flip_h = direction < 0
	
	# CRITICAL: Transition to fall state when velocity becomes positive (falling down)
	if character.velocity.y > 0:
		state_machine.change_state("fall")
		return
	
	if character.is_on_floor():
		character.velocity.y = 0
		character.jump_count = 0
		character.time_since_left_ground = 0.0
		_on_land()
		if direction != 0:
			state_machine.change_state("walk")
		else:
			state_machine.change_state("idle")

func _on_land():
	state_machine.sprite.scale = state_machine.data.land_squash_scale # Vector2(1.08, 0.92)

	var tween = state_machine.owner.create_tween()
	tween.tween_property(
		state_machine.sprite,
		"scale",
		Vector2.ONE,
		state_machine.data.land_squash_duration #0.12
	).set_trans(Tween.TRANS_ELASTIC)
	
func handle_input(event: InputEvent) -> void:
	#if Input.is_action_just_pressed("jump"):
		## Allow double jump if we haven't reached max
		#if jump_count < MAX_JUMPS:
			#state_machine.change_state("jump")
	if Input.is_action_just_pressed("jump") and character.can_jump():
		state_machine.change_state("jump")
	
	if Input.is_action_just_pressed("attack"):
		state_machine.change_state("attack")
