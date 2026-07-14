#boss_attack_state.gd
extends BossState

class_name BossAttackState

# Same frame-accurate trigger pattern used for the player/enemy attacks:
# connects to AnimatedSprite2D's frame_changed/animation_finished instead of
# Unity's AnimationToBossStateMachine bridge.

var state_data: DBossAttackState
var attack_position: Marker2D

var is_animation_finished: bool = false
var is_detecting_wall: bool = false
var is_detecting_ledge: bool = false
var has_triggered: bool = false

var movement: Movement
var stats: Stats
var death: Death
var collision_senses: CollisionSenses


func _init(p_state_machine: BossFiniteStateMachine, p_entity: BossEntity, p_anim_name: String, p_state_data: DBossAttackState, p_attack_position: Marker2D) -> void:
	super._init(p_state_machine, p_entity, p_anim_name)
	state_data = p_state_data
	attack_position = p_attack_position
	movement = core.get_core_component("Movement")
	stats = core.get_core_component("Stats")
	death = core.get_core_component("Death")
	collision_senses = core.get_core_component("CollisionSenses")


func do_checks() -> void:
	super.do_checks()
	is_detecting_ledge = collision_senses.check_ledge()
	is_detecting_wall = collision_senses.check_wall()


func enter() -> void:
	is_animation_finished = false
	has_triggered = false
	#print("BOSS ATTACK ENTER: anim_name=", anim_name, " sprite=", sprite, " has_anim=", (sprite.sprite_frames.has_animation(anim_name) if sprite else "NO SPRITE"), " trigger_frame=", state_data.trigger_frame, " projectile_scene=", state_data.projectile_scene)

	if sprite and sprite.sprite_frames.has_animation(anim_name):
		if not sprite.frame_changed.is_connected(_on_frame_changed):
			sprite.frame_changed.connect(_on_frame_changed)
		if not sprite.animation_finished.is_connected(_on_animation_finished):
			sprite.animation_finished.connect(_on_animation_finished, CONNECT_ONE_SHOT)
		sprite.play(anim_name)
		if state_data.trigger_frame == 0:
			trigger_attack()
			has_triggered = true
	else:
		#print("BOSS ATTACK: no matching animation found, firing immediately as fallback")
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
	#print("BOSS ATTACK frame_changed: current frame=", sprite.frame, " looking for trigger_frame=", state_data.trigger_frame, " anim match=", (sprite.animation == anim_name))	
	if sprite.animation == anim_name and sprite.frame == state_data.trigger_frame:
		trigger_attack()
		has_triggered = true


func _on_animation_finished() -> void:
	finish_attack()


func trigger_attack() -> void:
	#print("BOSS TRIGGER_ATTACK CALLED. projectile_scene=", state_data.projectile_scene, " attack_position=", attack_position, " attack_position_global=", (attack_position.global_position if attack_position else "NULL POSITION"))
	if not state_data.projectile_scene:
		push_warning("BossAttackState: no projectile_scene assigned")
		return

	var projectile = state_data.projectile_scene.instantiate()
	projectile.global_position = attack_position.global_position
	
	if "shooter" in projectile:
		projectile.shooter = entity

	#if "direction" in projectile:
		#projectile.direction = movement.facing_direction
	#if "speed" in projectile:
		#projectile.speed = state_data.projectile_speed
	#if "damage" in projectile:
		#projectile.damage = state_data.projectile_damage
	#if "shooter" in projectile:
		#projectile.shooter = entity
		
	# Preferred API: a fire(velocity, damage) method (e.g. HomingProjectile).
	if projectile.has_method("fire"):
		var fire_direction := Vector2(movement.facing_direction, 0)
		projectile.fire(fire_direction * state_data.projectile_speed, state_data.projectile_damage)
	else:
		# Fallback for a simpler projectile API with plain fields.
		if "direction" in projectile:
			projectile.direction = movement.facing_direction
		if "speed" in projectile:
			projectile.speed = state_data.projectile_speed
		if "damage" in projectile:
			projectile.damage = state_data.projectile_damage	

	entity.get_tree().current_scene.add_child(projectile)
	#print("BOSS PROJECTILE SPAWNED: ", projectile, " at ", projectile.global_position, " in_tree=", projectile.is_inside_tree(), " visible=", (projectile.get_node_or_null("AnimatedSprite2D").visible if projectile.get_node_or_null("AnimatedSprite2D") else "no sprite node"))


func finish_attack() -> void:
	is_animation_finished = true
