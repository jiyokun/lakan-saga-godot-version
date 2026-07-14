#projectile.gd
extends Area2D

class_name Projectile

@export var speed: float = 600.0
@export var damage: int = 1

var direction: int = 1  # 1 = moving right, -1 = moving left
var shooter: Node = null  # whoever fired this, so we don't hit ourselves
var exploded: bool = false  # guards against triggering the explosion twice

@onready var screen_notifier: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	screen_notifier.screen_exited.connect(_on_screen_exited)

	# Face the sprite the way the projectile is actually travelling.
	# Assumes your art is drawn facing right by default, same convention
	# the character sprite uses.
	sprite.flip_h = direction < 0

	# Plays whichever animation is set as the AnimatedSprite2D's default in
	# the SpriteFrames panel (call sprite.play("your_anim_name") instead if
	# you named it something other than "default").
	sprite.play()


func _physics_process(delta: float) -> void:
	if exploded:
		return
	position.x += speed * direction * delta


func _on_screen_exited() -> void:
	# Went off camera without hitting anything -- just clean it up silently,
	# no explosion needed.
	if not exploded:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if exploded or body == shooter:
		return

	if body.is_in_group("enemy") or body.is_in_group("boss"):
		if body.has_method("take_damage"):
			body.take_damage(damage)
		explode()
	elif body.is_in_group("ground"):
		explode()


func explode() -> void:
	exploded = true

	# Stop it from moving or hitting anything else while the explosion plays.
	collision_shape.set_deferred("disabled", true)

	sprite.animation_finished.connect(_on_explode_finished)
	sprite.play("explode")


func _on_explode_finished() -> void:
	queue_free()
