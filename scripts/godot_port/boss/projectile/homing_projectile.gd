#homing_projectile.gd
extends Area2D

class_name HomingProjectile

# NOTE ON THE NAME: despite being called "HomingProjectile" in the original,
# the actual active FixedUpdate() there had its continuous re-aim-every-frame
# logic commented out. What really runs is: aim once at the player's
# position at the moment it's fired, then fly in a straight line -- so
# that's what's ported here. If you actually want continuous homing (curving
# mid-flight to track the player), that's a small addition to
# _physics_process below -- flag it and I'll add it.

@export var damage: float = 10.0
@export var damage_radius: float = 0.3
@export_flags_2d_physics var what_is_player: int = 2

var velocity: Vector2 = Vector2.ZERO
var shooter: Node = null

@onready var screen_notifier: VisibleOnScreenNotifier2D = get_node_or_null("VisibleOnScreenNotifier2D")
@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")

const MAX_LIFETIME := 10.0  # matches the original's Destroy(gameObject, 10f)
var _time_alive: float = 0.0


#func _ready() -> void:
	#body_entered.connect(_on_body_entered)
	#if screen_notifier:
		#screen_notifier.screen_exited.connect(queue_free)
	#if sprite:
		#sprite.play()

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
		queue_free()
