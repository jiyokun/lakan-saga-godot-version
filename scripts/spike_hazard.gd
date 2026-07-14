#spike_hazard.gd
extends Area2D

class_name SpikeHazard

# Placeholder visual sized to match the real spikes.png (69x86) so the
# collision/placement is accurate now -- swap in the real sprite later
# without needing to touch size/position/collision at all.
@export var damage: float = 10.0

var _hit_bodies: Array = []


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _draw() -> void:
	var points = PackedVector2Array([
		Vector2(0, 86), Vector2(69, 86), Vector2(34.5, 0)
	])
	draw_colored_polygon(points, Color(0.8, 0.1, 0.1))


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(damage)


func _on_body_exited(body: Node) -> void:
	_hit_bodies.erase(body)
