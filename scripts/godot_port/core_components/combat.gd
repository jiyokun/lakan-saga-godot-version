#combat.gd
extends CoreComponent

class_name Combat

# Godot has no C# interfaces the same way -- other systems (e.g. the
# player's Projectile) just check has_method("take_damage") before calling
# this directly, same pattern we used for the player's projectile/enemy hookup.

@export var blink_duration: float = 0.7
@export var blink_count: int = 5
@export var invincibility_duration: float = 1.0  # How long invincibility lasts

var stats: Stats
var sprite: AnimatedSprite2D
var is_invulnerable: bool = false
var _is_blinking: bool = false

var character: CharacterBody2D
var original_collision_layer: int = 0
var original_collision_mask: int = 0

func _ready() -> void:
	super._ready()
	stats = core.get_core_component("Stats")
	character = core.get_parent()
	sprite = character.get_node_or_null("AnimatedSprite2D")
	# Store original collision settings
	if character:
		original_collision_layer = character.collision_layer
		original_collision_mask = character.collision_mask

func take_damage(amount: float) -> void:
	if is_invulnerable:
		return

	if not _is_blinking:
		_blink_damaged()

	stats.decrease_health(amount)
	# Start invincibility frames
	start_invincibility()
	

func _blink_damaged() -> void:
	_is_blinking = true
	is_invulnerable = true
	
	#var rest_color = Color.WHITE
	
	#if character and character.has_method("get_base_color"):
		#rest_color = character.get_base_color()

	if sprite:
		var base_color = sprite.modulate  # respect whatever tint was active (e.g. boss enraged red)
		var half_step = blink_duration / (blink_count * 2.0)
		for i in blink_count:
			sprite.modulate = Color(1, 0.3, 0.3)
			await get_tree().create_timer(half_step).timeout
			sprite.visible = false
			await get_tree().create_timer(half_step).timeout
			sprite.visible = true
			sprite.modulate = base_color #Color.WHITE
			var rest_color = Color.WHITE
			if character and character.has_method("get_base_color"):
				rest_color = character.get_base_color()
			sprite.modulate = rest_color
			await get_tree().create_timer(half_step).timeout

	is_invulnerable = false
	_is_blinking = false

func start_invincibility() -> void:
	if not character:
		return
	
	# Remove enemy layer from collision mask so enemies can't hit us
	# Assuming enemies are on layer 3
	#character.collision_mask = character.collision_mask & ~(1 << 2)  # Remove layer 3 (enemy layer)
	character.collision_mask = character.collision_mask & ~(1 << 2)  # Remove layer 3 only
		
	is_invulnerable = true
	
	# Create timer to re-enable collision
	var timer = get_tree().create_timer(invincibility_duration)
	timer.timeout.connect(_on_invincibility_end)

func _on_invincibility_end() -> void:
	if not character:
		return
	
	# Restore original collision settings
	character.collision_layer = original_collision_layer
	character.collision_mask = original_collision_mask
	
	is_invulnerable = false
	#print("Invincibility ended - collision restored")
