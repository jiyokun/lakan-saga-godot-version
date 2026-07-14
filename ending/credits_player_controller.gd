#credits_player_controller.gd
extends CharacterBody2D

class_name CreditsPlayerController

# Direct adaptation of PlayerBalloonController.cs -- horizontal move + a
# limited number of upward "flaps" (space bar), which reset once the
# player touches the ground. No enemies, no combat -- just movement.

@export var data: DCreditsMinigameData

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var remaining_flaps: int = 0
var score: int = 0

# NOTE: this does NOT end the minigame -- touching the ground/bottom
# collider is just a flap-reset beat in an endless faller, same as the
# dino-game comparison. The scene itself ends based on the credits text
# finishing (or the max_duration safety timer), not on this.
signal landed


func _ready() -> void:
	remaining_flaps = data.max_flaps


func _physics_process(delta: float) -> void:
	_handle_movement()
	_handle_flap()

	velocity.y += data.gravity * delta
	move_and_slide()

	if is_on_floor():
		if remaining_flaps < data.max_flaps:
			remaining_flaps = data.max_flaps
			landed.emit()


func _handle_movement() -> void:
	var move = Input.get_axis("move_left", "move_right")
	velocity.x = move * data.move_speed

	# Flip character sprite, same as transform.localScale flip in the original.
	if move > 0:
		sprite.flip_h = false
	elif move < 0:
		sprite.flip_h = true

	if sprite.sprite_frames and sprite.sprite_frames.has_animation("fly"):
		sprite.play("fly")


func _handle_flap() -> void:
	if Input.is_action_just_pressed("jump") and remaining_flaps > 0:
		velocity.y = -data.flap_force
		remaining_flaps -= 1
		if sprite.sprite_frames and sprite.sprite_frames.has_animation("flap"):
			sprite.play("flap")


func add_score(amount: int) -> void:
	score += amount
