#credits_collectible.gd
extends Area2D

class_name CreditsCollectible

@export var score_value: int = 10

@onready var sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	if sprite:
		sprite.play()


func _on_body_entered(body: Node) -> void:
	if body.has_method("add_score"):
		body.add_score(score_value)
	queue_free()
