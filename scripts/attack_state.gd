#attack_state.gd
extends StateInterface

class_name AttackState

var character: CharacterBody2D
var attack_finished: bool = false
var has_fired: bool = false

# Which frame (0-indexed) of the "attack" animation should spawn the
# projectile -- e.g. if your 6 frames are a windup/throw/follow-through,
# you probably want this around the frame where the hand actually
# releases the shot, not frame 0. Tune this in the editor by scrubbing
# through the animation and counting frames.
@export var fire_frame: int = 3

# Safety cap only -- if the "attack" animation is missing, or its Loop
# setting is left on (animation_finished never fires), this forces a
# transition out anyway so the character can never get stuck permanently.
#const MAX_ATTACK_TIME := 1.5
var safety_timer: float = 0.0

# Adjust this path to wherever you place projectile.tscn in your project.
const ProjectileScene := preload("res://scenes/projectile.tscn")


func enter(previous_state: String = "") -> void:
	character = state_machine.owner
	attack_finished = false
	has_fired = false
	safety_timer = 0.0

	if state_machine.sprite and state_machine.sprite.sprite_frames.has_animation("attack"):
		if not state_machine.sprite.frame_changed.is_connected(_on_sprite_frame_changed):
			state_machine.sprite.frame_changed.connect(_on_sprite_frame_changed)
		if not state_machine.sprite.animation_finished.is_connected(_on_attack_animation_finished):
			state_machine.sprite.animation_finished.connect(_on_attack_animation_finished, CONNECT_ONE_SHOT)

		state_machine.sprite.play("attack")

		# play() sets frame 0 directly without emitting frame_changed, so
		# handle the "fire on the very first frame" case manually here.
		if fire_frame == 0:
			fire_projectile()
			has_fired = true
	else:
		# No attack animation yet -- fall back to firing immediately and
		# reusing the jump pose, same as before.
		state_machine.sprite.play("jump") if state_machine.sprite else null
		fire_projectile()
		has_fired = true


func exit() -> void:
	if state_machine.sprite:
		if state_machine.sprite.frame_changed.is_connected(_on_sprite_frame_changed):
			state_machine.sprite.frame_changed.disconnect(_on_sprite_frame_changed)
		if state_machine.sprite.animation_finished.is_connected(_on_attack_animation_finished):
			state_machine.sprite.animation_finished.disconnect(_on_attack_animation_finished)


func _on_sprite_frame_changed() -> void:
	if has_fired:
		return
	if state_machine.sprite.animation == "attack" and state_machine.sprite.frame == fire_frame:
		fire_projectile()
		has_fired = true


func _on_attack_animation_finished() -> void:
	attack_finished = true


func fire_projectile() -> void:
	var projectile = ProjectileScene.instantiate()

	var facing_right = true
	if state_machine.sprite:
		facing_right = not state_machine.sprite.flip_h
	projectile.direction = 1 if facing_right else -1
	projectile.shooter = character

	var marker_name = "MuzzleRight" if facing_right else "MuzzleLeft"
	var marker = character.get_node_or_null(marker_name)
	if marker:
		projectile.global_position = marker.global_position
	else:
		var spawn_offset = Vector2(30 * projectile.direction, 0)
		projectile.global_position = character.global_position + spawn_offset

	character.get_tree().current_scene.add_child(projectile)


func physics_update(delta: float) -> void:
	safety_timer += delta

	#character.velocity.y += 980 * delta
	character.velocity.y += state_machine.data.gravity * delta

	var direction = Input.get_axis("move_left", "move_right")
	#character.velocity.x = direction * 200
	character.velocity.x = direction * state_machine.data.walk_speed
	if direction != 0 and state_machine.sprite:
		state_machine.sprite.flip_h = direction < 0

	character.move_and_slide()

	#var ready_to_leave = attack_finished or state_machine.data.attack_max_time# safety_timer >= MAX_ATTACK_TIME
	var ready_to_leave = attack_finished or safety_timer >= state_machine.data.attack_max_time
	
	if character.is_on_floor():
		character.velocity.y = 0

		if ready_to_leave:
			if direction != 0:
				state_machine.change_state("walk")
			else:
				state_machine.change_state("idle")
	else:
		if ready_to_leave and state_machine.sprite:
			state_machine.sprite.play("jump")
