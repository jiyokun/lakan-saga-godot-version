#fall_state.gd
extends StateInterface

class_name FallState

var character: CharacterBody2D

func enter(previous_state: String = "") -> void:
	character = state_machine.owner
	# Only start the coyote clock if we didn't get here from an actual jump
	# (i.e. we just walked off a ledge) -- jump_state already manages its
	# own descent, so don't reset the timer mid-jump.
	if previous_state != "jump":
		character.time_since_left_ground = 0.0
	if state_machine.sprite:
		state_machine.sprite.play("fall")  # Use jump animation for falling

func physics_update(delta):
	character.time_since_left_ground += delta
	# Apply gravity
	character.velocity.y += state_machine.data.fall_gravity * state_machine.data.fall_gravity_multiplier  * delta
	
	# Allow some horizontal movement while falling (air control)
	var direction = Input.get_axis("move_left", "move_right")
	character.velocity.x = direction * state_machine.data.walk_speed * state_machine.data.air_control_multiplier #0.8
	
	character.move_and_slide()
	
	# Flip sprite based on direction
	if direction != 0 and state_machine.sprite:
		state_machine.sprite.flip_h = direction < 0
	
	# Check if landed
	if character.is_on_floor():
		character.velocity.y = 0
		_on_land()  # Optional: add landing squash effect
		if direction != 0:
			state_machine.change_state("walk")
		else:
			state_machine.change_state("idle")

func _on_land():
	# Optional landing squash effect like in jump state
	if state_machine.sprite:
		state_machine.sprite.scale = state_machine.data.land_squash_scale #Vector2(1.08, 0.92)
		var tween = state_machine.owner.create_tween()
		tween.tween_property(
			state_machine.sprite,
			"scale",
			Vector2.ONE,
			state_machine.data.land_squash_duration #0.12
		).set_trans(Tween.TRANS_ELASTIC)

func handle_input(event: InputEvent) -> void:	
	if Input.is_action_just_pressed("jump") and character.can_jump():
		# Allow double jump while falling
		state_machine.change_state("jump")	
	if Input.is_action_just_pressed("attack"):
		state_machine.change_state("attack")
