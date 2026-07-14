#boss_state.gd
extends RefCounted

class_name BossState

var state_machine: BossFiniteStateMachine
var entity: BossEntity
var core: Core

var anim_name: String
var start_time: float = 0.0

var sprite: AnimatedSprite2D:
	get:
		return entity.sprite


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String) -> void:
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
