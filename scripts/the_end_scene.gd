#the_end_scene.gd
extends Control

class_name TheEndScene

@export var end_text: String = "GAME OVER"
@export var fade_in_duration: float = 2.0
@export var next_scene_path: String = "res://scenes/main_menu.tscn"
@export var auto_return_delay: float = 6.0

@onready var end_label: Label = $EndLabel

var _transitioning: bool = false


func _ready() -> void:
	end_label.text = end_text
	end_label.modulate.a = 0.0

	var tween = create_tween()
	tween.tween_property(end_label, "modulate:a", 1.0, fade_in_duration)

	await get_tree().create_timer(auto_return_delay).timeout
	_go_to_next_scene()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_go_to_next_scene()


func _go_to_next_scene() -> void:
	if _transitioning:
		return
	_transitioning = true

	var scene_transition = get_node_or_null("/root/SceneTransition")
	if scene_transition:
		scene_transition.fade_to_scene(next_scene_path)
	else:
		get_tree().change_scene_to_file(next_scene_path)
