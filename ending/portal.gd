#portal.gd
extends Area2D

class_name Portal

@export var next_scene_path: String = "res://scenes/stage_1_bossfight.tscn"

var _transitioning: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if _transitioning:
		return
	if not body.is_in_group("player"):
		return

	_transitioning = true

	var scene_transition = get_node_or_null("/root/SceneTransition")
	if scene_transition:
		scene_transition.fade_to_scene(next_scene_path)
	else:
		get_tree().change_scene_to_file(next_scene_path)
