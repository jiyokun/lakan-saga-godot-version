#enemy_attack_state.gd
extends EnemyState

class_name EnemyAttackState

# Godot equivalent of Unity's AnimationToStateMachine bridge: rather than an
# Animation Event calling TriggerAttack()/FinishAttack() on whichever state
# is "active", we connect directly to AnimatedSprite2D's frame_changed and
# animation_finished signals -- same pattern used for the player's attack.

var attack_position: Marker2D
var trigger_frame: int = 0

var is_animation_finished: bool = false
var is_player_in_min_agro_range: bool = false
var has_triggered: bool = false

var movement: Movement
var stats: Stats
var death: Death


func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String, p_attack_position: Marker2D, p_trigger_frame: int) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	attack_position = p_attack_position
	trigger_frame = p_trigger_frame
	movement = core.get_core_component("Movement")
	stats = core.get_core_component("Stats")
	death = core.get_core_component("Death")


func do_checks() -> void:
	super.do_checks()
	is_player_in_min_agro_range = entity.check_player_in_min_agro_range()


func enter() -> void:
	is_animation_finished = false
	has_triggered = false
	movement.set_velocity_x(0.0)

	if sprite and sprite.sprite_frames.has_animation(anim_name):
		if not sprite.frame_changed.is_connected(_on_frame_changed):
			sprite.frame_changed.connect(_on_frame_changed)
		if not sprite.animation_finished.is_connected(_on_animation_finished):
			sprite.animation_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)
		sprite.play(anim_name)

		if trigger_frame == 0:
			trigger_attack()
			has_triggered = true
	else:
		# No dedicated attack animation yet -- fire immediately as a fallback.
		trigger_attack()
		has_triggered = true
		is_animation_finished = true

	do_checks()


func exit() -> void:
	if sprite:
		if sprite.frame_changed.is_connected(_on_frame_changed):
			sprite.frame_changed.disconnect(_on_frame_changed)
		if sprite.animation_finished.is_connected(_on_animation_finished):
			sprite.animation_finished.disconnect(_on_animation_finished)

func _on_frame_changed() -> void:
	if has_triggered:
		return
	if sprite.animation == anim_name and sprite.frame == trigger_frame:
		trigger_attack()
		has_triggered = true

func _on_animation_finished() -> void:
	finish_attack()

func trigger_attack() -> void:
	pass

func finish_attack() -> void:
	is_animation_finished = true