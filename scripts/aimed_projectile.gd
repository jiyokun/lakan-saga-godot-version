#aimed_projectile.gd
extends Area2D

class_name AimedProjectile

# Renamed from "HomingProjectile" -- it never actually homes. It aims once
# at the player's position at the moment it's fired, then flies in a
# straight line for its whole lifetime. This is the boss's projectile
# (Boss2/Boss3) -- for a projectile that actually curves toward the player
# mid-flight, see manananggal_projectile.gd (Enemy3).

@export var damage: float = 10.0
@export var damage_radius: float = 0.3
@export_flags_2d_physics var what_is_player: int = 2

var velocity: Vector2 = Vector2.ZERO
var shooter: Node = null
var exploded: bool = false  # guards against triggering the explosion twice

@onready var screen_notifier: VisibleOnScreenNotifier2D = get_node_or_null("VisibleOnScreenNotifier2D")
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

const MAX_LIFETIME := 10.0
var _time_alive: float = 0.0


func _ready() -> void:
	collision_mask = what_is_player
	body_entered.connect(_on_body_entered)
	if screen_notifier:
		screen_notifier.screen_exited.connect(queue_free)
	if sprite:
		sprite.visible = true
		sprite.play()


func fire(p_velocity: Vector2, p_damage: float) -> void:
	velocity = p_velocity
	damage = p_damage
	rotation = velocity.angle()


func _physics_process(delta: float) -> void:
	position += velocity * delta

	_time_alive += delta
	if _time_alive >= MAX_LIFETIME:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body == shooter:
		return
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)
		explode()

func explode() -> void:
	exploded = true

	# Stop it from moving or hitting anything else while the explosion plays.
	collision_shape.set_deferred("disabled", true)
	sprite.animation_finished.connect(_on_explode_finished)
	sprite.play("explode")

func _on_explode_finished() -> void:
	queue_free()		
