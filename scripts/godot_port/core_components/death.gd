#death.gd
extends CoreComponent

class_name Death

# Kept intentionally simple here -- hook your loot drops, level-complete
# transitions, etc. into on_die() as your game grows (this is the Godot
# equivalent of HandleEnemyDeath()/HandlePlayerDeath() in Death.cs).

signal died

@export var game_over_scene_path: String = "res://scenes/game_over.tscn"
@export var death_transition_delay: float = 3.0  # matches WaitForLevelChange(3f, "GameOver")

var movement: Movement
var stats: Stats

func _ready() -> void:
	super._ready()
	movement = core.get_core_component("Movement")
	stats = core.get_core_component("Stats")
	
	if stats:
		stats.health_zero.connect(die) #_on_health_zero


func _on_health_zero() -> void:
	die()


func die() -> void:
	
	var character = core.get_parent()
	# Freeze processing IMMEDIATELY, before the die animation even starts --
	# previously this only happened after the animation finished, leaving a
	# window where the entity's state machine kept running (and could keep
	# attacking) for the entire duration of its own death animation.
	character.set_process(false)
	character.set_physics_process(false)
	if character.has_method("set_process_input"):
		character.set_process_input(false)
	
	if movement:
		movement.set_velocity_zero()
	elif character is CharacterBody2D:
		character.velocity = Vector2.ZERO	
	
	if character.is_in_group("player"):
		_handle_player_death(character)
	elif character.is_in_group("boss"):
		if character.has_method("handle_defeat"):
			character.handle_defeat()	
	else:
		_handle_enemy_death(character)
	
	#var sprite: AnimatedSprite2D = character.get_node_or_null("AnimatedSprite2D")
	#if sprite and sprite.sprite_frames.has_animation("die"):
		#sprite.play("die")
		#await sprite.animation_finished
#
	#died.emit()
	#character.queue_free()



func _handle_player_death(character: Node) -> void:
	# Equivalent of disabling PlayerInputHandler + Player script in
	# HandlePlayerDeath() -- freezes the state machine so the player just
	# sits on the die animation instead of still being controllable.
	
	#character.set_process(false)
	#character.set_physics_process(false)
	#character.set_process_input(false)
	#character.set_process_unhandled_input(false)
 
	await _play_die_animation(character)
 
	died.emit()
 
	# Equivalent of WaitForLevelChange(3f, "GameOver") -> LevelChanger.FadeToLevel("GameOver")
	await character.get_tree().create_timer(death_transition_delay).timeout
	SceneTransition.fade_to_scene(game_over_scene_path)
 
 
func _handle_enemy_death(character: Node) -> void:
	await _play_die_animation(character)
	died.emit()
	character.queue_free()
 
 
func _play_die_animation(character: Node) -> void:
	var sprite: AnimatedSprite2D = character.get_node_or_null("AnimatedSprite2D")
	if sprite and sprite.sprite_frames.has_animation("die"):
		sprite.play("die")
		await sprite.animation_finished
