#enemy_state.gd
extends RefCounted

class_name EnemyState

# Equivalent of Unity's EnemyState.cs. This is a plain RefCounted object,
# NOT a Node -- same as the original wasn't a MonoBehaviour. State objects
# are created once (in each Enemy's _ready()) and reused for the entity's
# whole lifetime, exactly like the original.

var state_machine: EnemyFiniteStateMachine
var entity: EnemyEntity
var core: Core

# Name of the AnimatedSprite2D animation this state plays. Godot's frame
# animation is a direct play(name) rather than Mecanim's SetBool, so unlike
# the original there's no separate "turn off the bool" step in exit().
var anim_name: String

var start_time: float = 0.0

var sprite: AnimatedSprite2D:
	get:
		return entity.sprite


func _init(p_state_machine: EnemyFiniteStateMachine, p_entity: EnemyEntity, p_anim_name: String) -> void:
	state_machine = p_state_machine
	entity = p_entity
	anim_name = p_anim_name
	core = p_entity.core


func enter() -> void:
	start_time = Time.get_ticks_msec() / 1000.0
	if sprite and sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)
	do_checks()


func exit() -> void:
	pass


func logic_update() -> void:
	pass


func physics_update() -> void:
	do_checks()


func do_checks() -> void:
	pass
